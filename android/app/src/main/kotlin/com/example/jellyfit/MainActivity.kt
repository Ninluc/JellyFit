package com.example.jellyfit

import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.OutputStream

class MainActivity : FlutterActivity() {
    private val cacheChannelName = "jellyfit/cache_storage"
    private val openStreams = mutableMapOf<String, OutputStream>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, cacheChannelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "beginWrite" -> result.success(beginWrite(call.arguments as Map<*, *>))
                        "writeChunk" -> {
                            writeChunk(call.arguments as Map<*, *>)
                            result.success(null)
                        }
                        "finishWrite" -> result.success(finishWrite(call.arguments as Map<*, *>))
                        "abortWrite" -> {
                            abortWrite(call.arguments as Map<*, *>)
                            result.success(null)
                        }
                        "delete" -> {
                            delete(call.arguments as Map<*, *>)
                            result.success(null)
                        }
                        "exists" -> result.success(exists(call.arguments as Map<*, *>))
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("cache_storage_error", error.message, null)
                }
            }
    }

    private fun beginWrite(arguments: Map<*, *>): String {
        val treeUri = Uri.parse(requireArgument(arguments, "treeUri"))
        val fileName = requireArgument(arguments, "fileName")
        val mimeType = requireArgument(arguments, "mimeType")
        val treeDocumentId = DocumentsContract.getTreeDocumentId(treeUri)
        val parentUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, treeDocumentId)
        val documentUri = DocumentsContract.createDocument(
            contentResolver,
            parentUri,
            mimeType,
            fileName
        ) ?: error("The selected folder refused to create the cache file.")
        val output = try {
            contentResolver.openOutputStream(documentUri, "w")
                ?: error("The selected folder refused to open the cache file.")
        } catch (error: Exception) {
            contentResolver.delete(documentUri, null, null)
            throw error
        }
        openStreams[documentUri.toString()] = output
        return documentUri.toString()
    }

    private fun writeChunk(arguments: Map<*, *>) {
        val documentUri = requireArgument(arguments, "documentUri")
        val bytes = arguments["bytes"] as? ByteArray
            ?: error("The cache write received invalid data.")
        val output = openStreams[documentUri]
            ?: error("The cache write is no longer active.")
        output.write(bytes)
    }

    private fun finishWrite(arguments: Map<*, *>): String {
        val documentUri = requireArgument(arguments, "documentUri")
        val finalName = requireArgument(arguments, "finalName")
        openStreams.remove(documentUri)?.use { it.flush() }
            ?: error("The cache write is no longer active.")
        val renamedUri = DocumentsContract.renameDocument(
            contentResolver,
            Uri.parse(documentUri),
            finalName
        ) ?: error("The selected folder could not finalize the cache file.")
        return renamedUri.toString()
    }

    private fun abortWrite(arguments: Map<*, *>) {
        val documentUri = requireArgument(arguments, "documentUri")
        openStreams.remove(documentUri)?.close()
        deleteDocument(documentUri)
    }

    private fun delete(arguments: Map<*, *>) {
        deleteDocument(requireArgument(arguments, "documentUri"))
    }

    private fun exists(arguments: Map<*, *>): Boolean {
        val uri = Uri.parse(requireArgument(arguments, "documentUri"))
        return try {
            val cursor = contentResolver.query(
                uri,
                arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID),
                null,
                null,
                null
            ) ?: return false
            cursor.use { it.moveToFirst() }
        } catch (_: SecurityException) {
            false
        }
    }

    private fun deleteDocument(documentUri: String) {
        contentResolver.delete(Uri.parse(documentUri), null, null)
    }

    private fun requireArgument(arguments: Map<*, *>, key: String): String {
        return arguments[key] as? String ?: error("Missing cache storage value: $key")
    }
}
