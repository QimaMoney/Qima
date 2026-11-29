package com.devlabtechnologies.qima

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** What Share › Qima accepts and how a shared file is named in the inbox. */
class ShareIntakeTest {

    @Test
    fun `statements, tables, pictures and text are accepted`() {
        assertEquals("pdf", ShareIntake.extensionFor("application/pdf"))
        assertEquals("csv", ShareIntake.extensionFor("text/comma-separated-values"))
        assertEquals("xlsx", ShareIntake.extensionFor("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
        assertEquals("xls", ShareIntake.extensionFor("application/vnd.ms-excel"))
        assertEquals("png", ShareIntake.extensionFor("image/png"))
        assertEquals("jpg", ShareIntake.extensionFor("image/jpeg; charset=binary"))
        assertEquals("txt", ShareIntake.extensionFor("text/plain"))
    }

    @Test
    fun `a generic type falls back to the name, anything else is refused`() {
        assertEquals("pdf", ShareIntake.extensionFor("application/octet-stream", "statement.PDF"))
        assertEquals("xlsx", ShareIntake.extensionFor(null, "march.xlsx"))
        assertNull(ShareIntake.extensionFor("application/zip", "backup.zip"))
        assertNull(ShareIntake.extensionFor("video/mp4", "clip.mp4"))
        assertNull(ShareIntake.extensionFor(null, null))
    }

    @Test
    fun `names are safe in their own folder`() {
        assertEquals("a-b-c.pdf", ShareIntake.safeName("a/b:c.pdf", "pdf"))
        assertEquals("-passwd.png", ShareIntake.safeName("../passwd", "png"))
        assertEquals("file.csv", ShareIntake.safeName("..", "csv"))
        assertEquals("file.pdf", ShareIntake.safeName(null, "pdf"))
        assertEquals("IMG_1.jpg", ShareIntake.safeName("IMG_1", "jpg"))
        assertEquals("scan.jpeg", ShareIntake.safeName("scan.jpeg", "jpg"))
        assertEquals(120 + 4, ShareIntake.safeName("x".repeat(300), "pdf").length)
    }
}
