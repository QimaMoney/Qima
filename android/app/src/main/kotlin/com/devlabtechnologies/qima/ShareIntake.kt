package com.devlabtechnologies.qima

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException

/**
 * Share › Qima on Android: what other apps send with `ACTION_SEND` and
 * `ACTION_SEND_MULTIPLE` goes into the same import inbox the iOS share
 * extension and the bank text messages use ([InboxWriter]), and Qima opens
 * the review. A file is copied as it is under a safe name; shared text is a
 * bank message with no sender.
 *
 * [receive] reads content URIs and so must run off the main thread.
 */
object ShareIntake {
    /** As on iOS: more than this in one share is left out. */
    const val MAX_ITEMS = 20

    /** A statement or a photo is a few MB; this keeps a wrong pick from filling the phone. */
    const val MAX_BYTES = 50L * 1024 * 1024

    enum class Problem { UNSUPPORTED, UNREADABLE, TOO_LARGE }

    /** How many items were kept and, if any was not, why (the first reason). */
    data class Outcome(val saved: Int, val problem: Problem?)

    private const val NAME_LENGTH = 120

    private val extensions = mapOf(
        "application/pdf" to "pdf",
        "text/csv" to "csv",
        "text/comma-separated-values" to "csv",
        "application/csv" to "csv",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" to "xlsx",
        "application/vnd.ms-excel" to "xls",
        "text/plain" to "txt",
        "image/png" to "png",
        "image/jpeg" to "jpg",
        "image/webp" to "webp",
        "image/heic" to "heic",
        "image/heif" to "heif",
        "image/gif" to "gif",
        "image/bmp" to "bmp",
    )

    private val knownExtensions = extensions.values.toSet() + setOf("jpeg")

    /** The file extension for what Qima reads, or null for anything else. */
    fun extensionFor(mime: String?, name: String? = null): String? {
        val type = mime?.substringBefore(';')?.trim()?.lowercase()
        if (type != null) {
            extensions[type]?.let { return it }
            if (type.startsWith("image/")) return type.substringAfter('/').takeIf { it.matches(Regex("[a-z0-9]{2,5}")) } ?: "img"
        }
        // Some apps send a generic type; the name's own extension then says.
        val own = name?.substringAfterLast('.', "")?.lowercase().orEmpty()
        return own.takeIf { it in knownExtensions }
    }

    /**
     * A name that is safe as a file in its own folder: no slashes or colons
     * (as on iOS), no control characters, no leading dots, at most 120
     * characters, and [extension] added when the name has none of its own.
     */
    fun safeName(name: String?, extension: String): String {
        var cleaned = (name ?: "").replace(Regex("[/\\\\:\\p{Cntrl}]"), "-").trim().trimStart('.').trim()
        if (cleaned.length > NAME_LENGTH) cleaned = cleaned.take(NAME_LENGTH).trim()
        if (cleaned.isEmpty()) cleaned = "file"
        val own = cleaned.substringAfterLast('.', "").lowercase()
        if (own != extension && own !in knownExtensions) cleaned = "$cleaned.$extension"
        return cleaned
    }

    /** Whether [intent] is something shared to Qima. */
    fun isShare(intent: Intent?): Boolean =
        intent?.action == Intent.ACTION_SEND || intent?.action == Intent.ACTION_SEND_MULTIPLE

    fun receive(context: Context, intent: Intent, now: Long = System.currentTimeMillis()): Outcome {
        val inbox = InboxWriter.inbox(context.filesDir)
        var saved = 0
        var problem: Problem? = null
        fun fail(p: Problem) {
            if (problem == null) problem = p
        }

        val uris = streams(intent).take(MAX_ITEMS)
        for (uri in uris) {
            when (val one = copy(context, inbox, uri, now)) {
                null -> saved++
                else -> fail(one)
            }
        }
        // Text with no file with it (a copied message, a link) is a bank message.
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()?.trim().orEmpty()
        if (uris.isEmpty()) {
            if (text.isEmpty()) {
                fail(Problem.UNSUPPORTED)
            } else if (InboxWriter.write(inbox, "Bank message.txt", now, message = true) { it.writeText(text); true }) {
                saved++
            } else {
                fail(Problem.UNREADABLE)
            }
        }
        return Outcome(saved, problem)
    }

    @Suppress("DEPRECATION")
    private fun streams(intent: Intent): List<Uri> {
        val out = LinkedHashSet<Uri>()
        // Each action carries its own kind of extra; asking for the other
        // makes Android log a type mismatch.
        if (intent.action == Intent.ACTION_SEND_MULTIPLE) {
            if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)?.let(out::addAll)
            } else {
                runCatching { intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM) }.getOrNull()?.let(out::addAll)
            }
        } else if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)?.let(out::add)
        } else {
            runCatching { intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM) }.getOrNull()?.let(out::add)
        }
        // Some apps put the file in the clip only.
        intent.clipData?.let { clip -> for (i in 0 until clip.itemCount) clip.getItemAt(i).uri?.let(out::add) }
        return out.toList()
    }

    /** Null when [uri] was kept, else why not. */
    private fun copy(context: Context, inbox: File, uri: Uri, now: Long): Problem? {
        val resolver = context.contentResolver
        var displayName: String? = null
        val mime: String?
        try {
            mime = resolver.getType(uri)
            // Not every provider has a name; the last path piece then does.
            if (uri.scheme == "content") {
                resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                    if (it.moveToFirst() && it.columnCount > 0) displayName = it.getString(0)
                }
            }
        } catch (_: SecurityException) {
            return Problem.UNREADABLE
        } catch (_: RuntimeException) {
            // A provider that answers badly still gets its file read below.
            return copyKnown(context, inbox, uri, now, null, displayName)
        }
        return copyKnown(context, inbox, uri, now, mime, displayName)
    }

    /**
     * Whether [uri] opens. A provider that has no type for a file it will
     * not hand over looks the same as one that holds a kind Qima can't read,
     * and the person needs to know which it is.
     */
    private fun readable(context: Context, uri: Uri): Boolean = try {
        context.contentResolver.openInputStream(uri)?.use { true } ?: false
    } catch (_: SecurityException) {
        false
    } catch (_: IOException) {
        false
    }

    private fun copyKnown(context: Context, inbox: File, uri: Uri, now: Long, mime: String?, displayName: String?): Problem? {
        val name = displayName ?: uri.lastPathSegment?.substringAfterLast('/')
        val extension = extensionFor(mime, name) ?: return if (readable(context, uri)) Problem.UNSUPPORTED else Problem.UNREADABLE
        var problem: Problem? = null
        val kept = InboxWriter.write(inbox, safeName(name, extension), now) { target ->
            try {
                val input = context.contentResolver.openInputStream(uri)
                if (input == null) {
                    problem = Problem.UNREADABLE
                    return@write false
                }
                input.use { source ->
                    target.outputStream().use { sink ->
                        val buffer = ByteArray(64 * 1024)
                        var total = 0L
                        while (true) {
                            val n = source.read(buffer)
                            if (n < 0) break
                            total += n
                            if (total > MAX_BYTES) {
                                problem = Problem.TOO_LARGE
                                return@write false
                            }
                            sink.write(buffer, 0, n)
                        }
                        if (total == 0L) {
                            problem = Problem.UNREADABLE
                            return@write false
                        }
                    }
                }
                true
            } catch (_: SecurityException) {
                // The sender took the permission back (or it never reached Qima).
                problem = Problem.UNREADABLE
                false
            } catch (_: FileNotFoundException) {
                problem = Problem.UNREADABLE
                false
            } catch (_: IOException) {
                problem = Problem.UNREADABLE
                false
            }
        }
        return if (kept) null else problem ?: Problem.UNREADABLE
    }
}
