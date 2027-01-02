package app.goaltracker.goal_tracker

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.os.SystemClock
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.concurrent.Semaphore
import java.util.concurrent.SynchronousQueue
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicLong
import java.util.concurrent.atomic.AtomicReference

class MainActivity : FlutterActivity() {
    private class FileRequest(
        val reply: MethodChannel.Result,
        val file: File,
        val writing: Boolean,
    ) {
        val completed = AtomicBoolean(false)
        val lastProgress = AtomicLong(SystemClock.elapsedRealtime())
        val opening = CancellationSignal()
        val descriptor = AtomicReference<ParcelFileDescriptor>()
        var transferring = false
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingFile: FileRequest? = null
    private val backupCache get() = File(cacheDir, "backup-transfer")

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        if (backupCacheCleaned.compareAndSet(false, true)) {
            recoverBackupCache()
        }
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "goal_tracker/backup_files")
            .setMethodCallHandler { call, reply ->
                if (call.method == "prepare") {
                    try {
                        backupCache.mkdirs()
                        reply.success(File.createTempFile("backup-", ".json", backupCache).absolutePath)
                    } catch (_: IOException) {
                        reply.error("file_access_failed", null, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method !in setOf("read", "write")) {
                    reply.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingFile != null) {
                    reply.error("file_busy", null, null)
                    return@setMethodCallHandler
                }

                val writing = call.method == "write"
                val path = call.argument<String>("path")
                val mimeType = call.argument<String>("mimeType")
                val fileName = call.argument<String>("fileName")
                val file = try {
                    path?.let { File(it).canonicalFile }?.takeIf {
                        it.parentFile == backupCache.canonicalFile &&
                            it.name.startsWith("backup-") && it.name.endsWith(".json") && it.isFile
                    }
                } catch (_: IOException) {
                    null
                }
                if (file == null || mimeType == null || (writing && fileName == null)) {
                    reply.error("invalid_arguments", null, null)
                    return@setMethodCallHandler
                }

                val intent = Intent(
                    if (writing) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT,
                ).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = mimeType
                    if (writing) putExtra(Intent.EXTRA_TITLE, fileName)
                }
                // Reserve a worker before the picker can create an output file.
                if (!fileWorkers.tryAcquire()) {
                    reply.error("file_busy", null, null)
                    return@setMethodCallHandler
                }
                pendingFile = FileRequest(reply, file, writing)
                try {
                    startActivityForResult(intent, pickerRequestCode)
                } catch (_: android.content.ActivityNotFoundException) {
                    pendingFile = null
                    fileWorkers.release()
                    reply.error("picker_unavailable", null, null)
                } catch (_: SecurityException) {
                    pendingFile = null
                    fileWorkers.release()
                    reply.error("file_access_failed", null, null)
                }
            }
    }

    private fun recoverBackupCache() {
        // Other activities or engines in this process may have live transfers.
        // Flutter also uses the Android cache directory as Directory.systemTemp.
        runCatching {
            val root = cacheDir.canonicalFile
            val transfer = File(root, "backup-transfer")
            if (transfer == transfer.canonicalFile) {
                transfer.listFiles()?.forEach { file ->
                    if (file.isFile && file.name.startsWith("backup-") && file.name.endsWith(".json")) {
                        file.delete()
                    }
                }
            }
            root.listFiles()?.forEach { staging ->
                if (staging.name.startsWith("goal-backup-stage-") &&
                    staging.isDirectory && staging == staging.canonicalFile
                ) {
                    for (name in stagingDatabaseFiles) {
                        File(staging, name).delete()
                    }
                    staging.delete() // Only removes the directory if empty.
                }
            }
        }
    }

    override fun onDestroy() {
        if (pendingFile?.transferring == false) {
            pendingFile = null
            fileWorkers.release()
        }
        super.onDestroy()
    }

    @Deprecated("The document picker returns through FlutterActivity's activity result callback.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pickerRequestCode) return
        val request = pendingFile ?: return
        if (resultCode != Activity.RESULT_OK) {
            pendingFile = null
            fileWorkers.release()
            request.reply.success(null)
            return
        }
        val uri = data?.data
        if (uri == null || uri.scheme != "content") {
            pendingFile = null
            fileWorkers.release()
            request.reply.error("file_access_failed", null, null)
            return
        }

        request.transferring = true
        transferFile(uri, request)
    }

    private fun transferFile(uri: Uri, request: FileRequest) {
        // The picker is untimed. After selection, keep the deadline relative
        // to the most recent progress so a large local file can finish.
        request.lastProgress.set(SystemClock.elapsedRealtime())
        val timeout = object : Runnable {
            override fun run() {
                val remaining = fileTimeoutMillis -
                    (SystemClock.elapsedRealtime() - request.lastProgress.get())
                if (remaining > 0) {
                    if (!request.completed.get()) mainHandler.postDelayed(this, remaining)
                    return
                }
                if (request.completed.compareAndSet(false, true)) {
                    pendingFile = null
                    request.reply.error("file_timeout", null, null)
                    cancelWorkers.execute {
                        // Provider cancellation and descriptor closure can also block.
                        runCatching {
                            val descriptor = request.descriptor.get()
                            when {
                                descriptor == null -> request.opening.cancel()
                                request.writing -> descriptor.closeWithError("Backup timed out")
                                else -> descriptor.close()
                            }
                        }
                    }
                }
            }
        }
        mainHandler.postDelayed(timeout, fileTimeoutMillis)
        Thread {
            var saved = false
            try {
                readOrWrite(uri, request)
                saved = finishTransfer(request, timeout) { it.success(true) }
            } catch (_: IOException) {
                finishTransfer(request, timeout) { it.error("file_access_failed", null, null) }
            } catch (_: RuntimeException) {
                finishTransfer(request, timeout) { it.error("file_access_failed", null, null) }
            } finally {
                // ACTION_CREATE_DOCUMENT gives us a new document. Never delete a
                // document selected for reading or one whose export succeeded.
                if (request.writing && !saved) {
                    runCatching { DocumentsContract.deleteDocument(contentResolver, uri) }
                }
                fileWorkers.release()
            }
        }.start()
    }

    private fun finishTransfer(
        request: FileRequest,
        timeout: Runnable,
        respond: (MethodChannel.Result) -> Unit,
    ): Boolean {
        if (!request.completed.compareAndSet(false, true)) return false
        mainHandler.removeCallbacks(timeout)
        mainHandler.post {
            pendingFile = null
            respond(request.reply)
        }
        return true
    }

    private fun readOrWrite(uri: Uri, request: FileRequest) {
        val mode = if (request.writing) "wt" else "r"
        val descriptor = contentResolver.openFileDescriptor(uri, mode, request.opening)
            ?: throw IOException()
        request.descriptor.set(descriptor)
        try {
            if (request.completed.get()) {
                descriptor.close()
                throw IOException()
            }
            if (request.writing) {
                ParcelFileDescriptor.AutoCloseOutputStream(descriptor).use { output ->
                    request.file.inputStream().use { input -> copyBackup(input, output, request) }
                }
            } else {
                ParcelFileDescriptor.AutoCloseInputStream(descriptor).use { input ->
                    // No MODE_CREATE. A timed-out request must not recreate a
                    // temporary file Dart has already deleted.
                    val local = ParcelFileDescriptor.open(
                        request.file,
                        ParcelFileDescriptor.MODE_WRITE_ONLY or ParcelFileDescriptor.MODE_TRUNCATE,
                    )
                    ParcelFileDescriptor.AutoCloseOutputStream(local).use { output ->
                        copyBackup(input, output, request)
                    }
                }
            }
        } finally {
            request.descriptor.set(null)
        }
    }

    private fun copyBackup(input: InputStream, output: OutputStream, request: FileRequest) {
        val buffer = ByteArray(64 * 1024)
        while (!request.completed.get()) {
            val count = input.read(buffer)
            if (count == -1) return
            if (count == 0) continue
            if (request.completed.get()) break
            output.write(buffer, 0, count)
            request.lastProgress.set(SystemClock.elapsedRealtime())
        }
        throw IOException()
    }

    private companion object {
        const val pickerRequestCode = 2308
        const val fileTimeoutMillis = 15_000L
        val backupCacheCleaned = AtomicBoolean(false)
        val stagingDatabaseFiles = listOf(
            "validation.sqlite",
            "validation.sqlite-journal",
            "validation.sqlite-wal",
            "validation.sqlite-shm",
        )
        // Allow a retry even while a timed-out provider is still unwinding.
        val fileWorkers = Semaphore(2)
        val cancelWorkers = ThreadPoolExecutor(
            0, 2, 30, TimeUnit.SECONDS, SynchronousQueue(),
            ThreadPoolExecutor.DiscardPolicy(),
        )
    }
}
