package com.example.streamnest

/** CI emulator copy only (added by tv-src-check.yml, never in the app): opens and plays the title written in files/tvopen.txt ("tt… movie Name"). */
object TvTestOpen {
    suspend fun loop(ctx: android.content.Context, open: (String, String, String) -> Unit) {
        val f = java.io.File(ctx.filesDir, "tvopen.txt")
        while (true) {
            kotlinx.coroutines.delay(1_000)
            if (!f.exists()) continue
            val p = runCatching { f.readText().trim().split(" ", limit = 3) }.getOrDefault(emptyList()); f.delete()
            if (p.size >= 2) { ActLog.add("APP", "TEST: open ${p.getOrNull(2)} (${p[0]}, ${p[1]})"); open(p[0], p[1], p.getOrNull(2) ?: "") }
        }
    }
}
