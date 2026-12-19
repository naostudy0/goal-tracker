package app.goaltracker.goal_tracker

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.Semaphore
import java.util.concurrent.SynchronousQueue
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicReference

class MainActivity : FlutterActivity() {
    private class FileRequest(
        val reply: MethodChannel.Result,
        val contents: ByteArray?,
    ) {
        val completed = AtomicBoolean(false)
        val opening = CancellationSignal()
        val descriptor = AtomicReference<ParcelFileDescriptor>()
        var transferring = false
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingFile: FileRequest? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "goal_tracker/backup_files")
            .setMethodCallHandler { call, reply ->
                if (call.method !in setOf("read", "write")) {
                    reply.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingFile != null) {
                    reply.error("file_busy", null, null)
                    return@setMethodCallHandler
                }

                val writing = call.method == "write"
                val contents = call.argument<ByteArray>("contents")
                val mimeType = call.argument<String>("mimeType")
                val fileName = call.argument<String>("fileName")
                if (mimeType == null || (writing && (contents == null || fileName == null))) {
                    reply.error("invalid_arguments", null, null)
                    return@setMethodCallHandler
                }
                if (contents != null && contents.size > maxFileBytes) {
                    reply.error("file_too_large", null, null)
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
                pendingFile = FileRequest(reply, contents)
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
        // Keep the picker untimed. From here, opening, transferring, and closing
        // the file all share one deadline.
        val timeout = Runnable {
            if (request.completed.compareAndSet(false, true)) {
                pendingFile = null
                request.reply.error("file_timeout", null, null)
                cancelWorkers.execute {
                    // Provider cancellation and descriptor closure can also block.
                    runCatching {
                        val descriptor = request.descriptor.get()
                        when {
                            descriptor == null -> request.opening.cancel()
                            request.contents != null -> descriptor.closeWithError("Backup timed out")
                            else -> descriptor.close()
                        }
                    }
                }
            }
        }
        mainHandler.postDelayed(timeout, fileTimeoutMillis)
        Thread {
            var saved = false
            try {
                val result = readOrWrite(uri, request)
                saved = finishTransfer(request, timeout) { it.success(result) }
            } catch (_: FileTooLargeException) {
                finishTransfer(request, timeout) { it.error("file_too_large", null, null) }
            } catch (_: IOException) {
                finishTransfer(request, timeout) { it.error("file_access_failed", null, null) }
            } catch (_: RuntimeException) {
                finishTransfer(request, timeout) { it.error("file_access_failed", null, null) }
            } finally {
                // ACTION_CREATE_DOCUMENT gives us a new document. Never delete a
                // document selected for reading or one whose export succeeded.
                if (request.contents != null && !saved) {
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

    private fun readOrWrite(uri: Uri, request: FileRequest): Any {
        val contents = request.contents
        val mode = if (contents == null) "r" else "wt"
        val descriptor = contentResolver.openFileDescriptor(uri, mode, request.opening)
            ?: throw IOException()
        request.descriptor.set(descriptor)
        try {
            // Opening may have completed after the deadline even if the provider
            // ignored cancellation. In that case no bytes should be transferred.
            if (request.completed.get()) {
                descriptor.close()
                throw IOException()
            }
            if (contents != null) {
                ParcelFileDescriptor.AutoCloseOutputStream(descriptor).use { it.write(contents) }
                return true
            }
            return ParcelFileDescriptor.AutoCloseInputStream(descriptor).use(::readBackup)
        } finally {
            request.descriptor.set(null)
        }
    }

    private fun readBackup(input: InputStream): ByteArray {
        val output = ByteArrayOutputStream()
        val buffer = ByteArray(8192)
        while (true) {
            val bytesRead = input.read(buffer)
            if (bytesRead == -1) break
            if (output.size() + bytesRead > maxFileBytes) throw FileTooLargeException()
            output.write(buffer, 0, bytesRead)
        }
        return output.toByteArray()
    }

    private class FileTooLargeException : IOException()

    private companion object {
        const val pickerRequestCode = 2308
        const val maxFileBytes = 1024 * 1024
        const val fileTimeoutMillis = 15_000L
        // Allow a retry even while a timed-out provider is still unwinding.
        val fileWorkers = Semaphore(2)
        val cancelWorkers = ThreadPoolExecutor(
            0, 2, 30, TimeUnit.SECONDS, SynchronousQueue(),
            ThreadPoolExecutor.DiscardPolicy(),
        )
    }
}
