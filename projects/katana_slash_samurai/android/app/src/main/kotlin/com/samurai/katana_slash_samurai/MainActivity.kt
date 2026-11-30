package com.samurai.katana_slash_samurai

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "katana_slash_samurai/native"
    private var soundPool: SoundPool? = null
    private val loadedSounds = mutableMapOf<String, Int>()
    private val pendingPlay = mutableSetOf<Int>()
    private var bgmPlayer: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        soundPool = SoundPool.Builder()
            .setMaxStreams(8)
            .setAudioAttributes(attrs)
            .build().apply {
                setOnLoadCompleteListener { sp, sampleId, status ->
                    if (status == 0 && pendingPlay.remove(sampleId)) {
                        sp.play(sampleId, 0.85f, 0.85f, 1, 0, 1.0f)
                    }
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playSfx" -> {
                        val key = call.argument<String>("name") ?: call.argument<String>("key") ?: "sfx"
                        val bytes = call.argument<ByteArray>("bytes")
                        if (bytes != null) {
                            playSfx(key, bytes)
                        }
                        result.success(true)
                    }
                    "playBgm" -> {
                        val key = call.argument<String>("name") ?: call.argument<String>("key") ?: "bgm"
                        val bytes = call.argument<ByteArray>("bytes")
                        if (bytes != null) {
                            playBgm(key, bytes)
                        }
                        result.success(true)
                    }
                    "stopBgm" -> {
                        stopBgm()
                        result.success(true)
                    }
                    "getSaveDir" -> {
                        result.success(filesDir.absolutePath)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun playSfx(key: String, bytes: ByteArray) {
        val sp = soundPool ?: return
        val existing = loadedSounds[key]
        if (existing != null) {
            sp.play(existing, 0.85f, 0.85f, 1, 0, 1.0f)
            return
        }

        try {
            val tempFile = File.createTempFile("sfx_$key", ".wav", cacheDir)
            tempFile.deleteOnExit()
            tempFile.writeBytes(bytes)
            val sampleId = sp.load(tempFile.absolutePath, 1)
            loadedSounds[key] = sampleId
            pendingPlay.add(sampleId)
        } catch (_: Exception) {}
    }

    private fun playBgm(key: String, bytes: ByteArray) {
        try {
            stopBgm()
            val tempFile = File.createTempFile("bgm_$key", ".wav", cacheDir)
            tempFile.deleteOnExit()
            tempFile.writeBytes(bytes)

            bgmPlayer = MediaPlayer().apply {
                setDataSource(tempFile.absolutePath)
                isLooping = true
                setVolume(0.55f, 0.55f)
                prepare()
                start()
            }
        } catch (_: Exception) {}
    }

    private fun stopBgm() {
        try {
            bgmPlayer?.apply {
                if (isPlaying) stop()
                release()
            }
            bgmPlayer = null
        } catch (_: Exception) {}
    }

    override fun onDestroy() {
        stopBgm()
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }
}
