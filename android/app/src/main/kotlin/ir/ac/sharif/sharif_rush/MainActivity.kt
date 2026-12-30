package ir.ac.sharif.sharif_rush

import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pool: SoundPool? = null
    private var channel: MethodChannel? = null
    private val soundIds = mutableMapOf<String, Int>()
    private val loadedIds = mutableSetOf<Int>()
    private val recentStreams = ArrayDeque<Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val sounds = SoundPool.Builder()
            .setMaxStreams(4)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .build()
        pool = sounds
        sounds.setOnLoadCompleteListener { _, sampleId, status ->
            if (status == 0) loadedIds.add(sampleId)
        }
        soundIds["coin"] = sounds.load(this, R.raw.sfx_coin, 1)
        soundIds["damage"] = sounds.load(this, R.raw.sfx_damage, 1)
        soundIds["shield"] = sounds.load(this, R.raw.sfx_shield, 1)

        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "sharif_rush/sfx"
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        val id = (call.arguments as? String)?.let { soundIds[it] }
                        if (id != null && id in loadedIds) {
                            val stream = sounds.play(id, 0.65f, 0.65f, 1, 0, 1.0f)
                            if (stream != 0) {
                                recentStreams.addLast(stream)
                                if (recentStreams.size > 12) {
                                    sounds.stop(recentStreams.removeFirst())
                                }
                            }
                        }
                        result.success(null)
                    }
                    "stop" -> {
                        stopSounds()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun stopSounds() {
        recentStreams.forEach { pool?.stop(it) }
        recentStreams.clear()
    }

    override fun onPause() {
        stopSounds()
        super.onPause()
    }

    override fun onDestroy() {
        channel?.setMethodCallHandler(null)
        channel = null
        stopSounds()
        pool?.release()
        pool = null
        super.onDestroy()
    }
}
