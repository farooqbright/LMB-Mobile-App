package com.myskoolix.lmssystem

import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val filesChannel = "com.myskoolix.lmssystem/files"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, filesChannel)
            .setMethodCallHandler { call, result ->
                if (call.method != "savePdfToDocuments") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val filename = call.argument<String>("filename") ?: "document.pdf"
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes == null) {
                    result.error("no_bytes", "Missing file bytes.", null)
                    return@setMethodCallHandler
                }

                try {
                    result.success(savePdfToDocuments(filename, bytes))
                } catch (error: Exception) {
                    result.error(
                        "save_failed",
                        error.message ?: "Unable to save the PDF.",
                        null,
                    )
                }
            }
    }

    private fun savePdfToDocuments(filename: String, bytes: ByteArray): String {
        val safeName = filename.replace(Regex("[\\\\/]+"), "-")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, safeName)
                put(MediaStore.MediaColumns.MIME_TYPE, "application/pdf")
                put(
                    MediaStore.MediaColumns.RELATIVE_PATH,
                    Environment.DIRECTORY_DOCUMENTS + "/Skoolix",
                )
            }
            val uri = contentResolver.insert(
                MediaStore.Files.getContentUri("external"),
                values,
            ) ?: throw IllegalStateException("Unable to create file in Documents/Skoolix.")
            contentResolver.openOutputStream(uri)?.use { output ->
                output.write(bytes)
                output.flush()
            } ?: throw IllegalStateException("Unable to write PDF.")
            return "Documents/Skoolix/$safeName"
        }

        val dir = File(
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
            "Skoolix",
        )
        if (!dir.exists() && !dir.mkdirs()) {
            throw IllegalStateException("Unable to create Documents/Skoolix.")
        }
        val file = uniqueFile(dir, safeName)
        FileOutputStream(file).use { output ->
            output.write(bytes)
            output.flush()
        }
        return "Documents/Skoolix/${file.name}"
    }

    private fun uniqueFile(dir: File, filename: String): File {
        val file = File(dir, filename)
        if (!file.exists()) return file
        val dot = filename.lastIndexOf('.')
        val stem = if (dot > 0) filename.substring(0, dot) else filename
        val ext = if (dot > 0) filename.substring(dot) else ""
        var index = 1
        while (true) {
            val candidate = File(dir, "$stem ($index)$ext")
            if (!candidate.exists()) return candidate
            index++
        }
    }
}
