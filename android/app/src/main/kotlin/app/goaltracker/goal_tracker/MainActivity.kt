package app.goaltracker.goal_tracker

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException

class MainActivity : FlutterActivity() {
    private data class FileRequest(
        val reply: MethodChannel.Result,
        val contents: ByteArray?,
    )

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
                pendingFile = FileRequest(reply, contents)
                try {
                    startActivityForResult(intent, pickerRequestCode)
                } catch (_: android.content.ActivityNotFoundException) {
                    pendingFile = null
                    reply.error("picker_unavailable", null, null)
                } catch (_: SecurityException) {
                    pendingFile = null
                    reply.error("file_access_failed", null, null)
                }
            }
    }

    @Deprecated("The document picker returns through FlutterActivity's activity result callback.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pickerRequestCode) return
        val request = pendingFile ?: return
        if (resultCode != Activity.RESULT_OK) {
            pendingFile = null
            request.reply.success(null)
            return
        }
        val uri = data?.data
        if (uri == null || uri.scheme != "content") {
            pendingFile = null
            request.reply.error("file_access_failed", null, null)
            return
        }

        Thread {
            try {
                val result = readOrWrite(uri, request.contents)
                runOnUiThread {
                    pendingFile = null
                    request.reply.success(result)
                }
            } catch (_: FileTooLargeException) {
                replyWithFileError(request, "file_too_large")
            } catch (_: IOException) {
                replyWithFileError(request, "file_access_failed")
            } catch (_: SecurityException) {
                replyWithFileError(request, "file_access_failed")
            } catch (_: IllegalArgumentException) {
                replyWithFileError(request, "file_access_failed")
            }
        }.start()
    }

    private fun readOrWrite(uri: Uri, contents: ByteArray?): Any {
        if (contents != null) {
            val stream = contentResolver.openOutputStream(uri, "wt") ?: throw IOException()
            stream.use { it.write(contents) }
            return true
        }

        val stream = contentResolver.openInputStream(uri) ?: throw IOException()
        return stream.use { input ->
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(8192)
            while (true) {
                val bytesRead = input.read(buffer)
                if (bytesRead == -1) break
                if (output.size() + bytesRead > maxFileBytes) throw FileTooLargeException()
                output.write(buffer, 0, bytesRead)
            }
            output.toByteArray()
        }
    }

    private fun replyWithFileError(request: FileRequest, code: String) {
        runOnUiThread {
            pendingFile = null
            request.reply.error(code, null, null)
        }
    }

    private class FileTooLargeException : IOException()

    private companion object {
        const val pickerRequestCode = 2308
        const val maxFileBytes = 1024 * 1024
    }
}
