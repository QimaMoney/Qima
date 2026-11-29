package com.devlabtechnologies.qima

import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.UUID

/**
 * Writes one item into Qima's import inbox (`FolderInbox` in Dart, the
 * app's files folder) the way the iOS share extension does: a folder of
 * `<id>/<file>` plus `<id>/meta.json` (`name`, `receivedAt`, and
 * `kind: message` with an optional `sender`), written under a dotted name
 * and renamed into place once complete so the app never sees half a file.
 */
object InboxWriter {
    /** The folder `FolderInbox` reads (`getApplicationSupportDirectory()/import_inbox`). */
    fun inbox(filesDir: File): File = File(filesDir, "import_inbox").apply { mkdirs() }

    /**
     * Calls [fill] with the file to write, then completes the item. False
     * (and nothing left behind) when [fill] throws or returns false.
     */
    fun write(inbox: File, name: String, at: Long, message: Boolean = false, sender: String? = null, fill: (File) -> Boolean): Boolean {
        val id = UUID.randomUUID().toString()
        val staging = File(inbox, ".$id")
        if (!staging.mkdirs()) return false
        var done = false
        try {
            if (!fill(File(staging, name))) return false
            val meta = JSONObject().put("name", name).put("receivedAt", iso(at))
            if (message) meta.put("kind", "message")
            if (!sender.isNullOrBlank()) meta.put("sender", sender.trim())
            File(staging, "meta.json").writeText(meta.toString())
            done = staging.renameTo(File(inbox, id))
            return done
        } catch (_: java.io.IOException) {
            return false
        } finally {
            if (!done) staging.deleteRecursively()
        }
    }

    private fun iso(at: Long): String =
        SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US).apply { timeZone = TimeZone.getTimeZone("UTC") }.format(Date(at))
}
