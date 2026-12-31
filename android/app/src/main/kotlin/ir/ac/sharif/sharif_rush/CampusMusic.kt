package ir.ac.sharif.sharif_rush

import android.content.Context
import android.media.MediaPlayer

/**
 * One long-form music player. SoundPool remains responsible for short effects.
 * Flutter selects the track; the Activity enforces background silence.
 */
internal class CampusMusic(private val context: Context) {
    private var player: MediaPlayer? = null
    private var resource: Int? = null
    private var foreground = true
    private var requested = false

    fun command(mode: String): Boolean {
        when (mode) {
            "menu" -> play(R.raw.music_menu, restart = false)
            "game" -> play(R.raw.music_game, restart = false)
            "restartGame" -> play(R.raw.music_game, restart = true)
            "pause" -> pause()
            "stop" -> stop()
            else -> return false
        }
        return true
    }

    private fun play(id: Int, restart: Boolean) {
        try {
            if (resource != id || player == null || restart) {
                stop()
                player = MediaPlayer.create(context, id)
                resource = id
                player?.apply {
                    isLooping = true
                    val volume = if (id == R.raw.music_menu) 0.55f else 0.35f
                    setVolume(volume, volume)
                    setOnErrorListener { failed, _, _ ->
                        if (player === failed) this@CampusMusic.stop()
                        true
                    }
                }
            }
            requested = true
            startIfAllowed()
        } catch (_: Exception) {
            // Optional audio must not interrupt gameplay on a device with
            // unavailable or failing media playback.
            stop()
        }
    }

    private fun startIfAllowed() {
        if (!foreground || !requested) return
        try {
            val current = player
            if (current != null && !current.isPlaying) current.start()
        } catch (_: IllegalStateException) {
            stop()
        }
    }

    private fun pause() {
        requested = false
        try {
            val current = player
            if (current != null && current.isPlaying) current.pause()
        } catch (_: IllegalStateException) {
            stop()
        }
    }

    fun onPause() {
        foreground = false
        pause()
    }

    fun onResume() {
        foreground = true
        // Resume only if a fresh Flutter command arrived while backgrounded.
        // Merely returning from an Android interruption never resumes a run.
        startIfAllowed()
    }

    fun stop() {
        requested = false
        val old = player
        player = null
        resource = null
        old?.release()
    }
}
