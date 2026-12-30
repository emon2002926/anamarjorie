package com.example.anamarjorie

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.view.WindowManager
import androidx.annotation.OptIn
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.DefaultEncoderFactory
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.Transformer
import androidx.media3.transformer.VideoEncoderSettings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // See lib/features/memories/services/video_still.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "anamarjorie/video_still")
            .setMethodCallHandler { call, result ->
                val url = call.argument<String>("url")
                val pixels = call.argument<Int>("pixels")
                if (call.method != "read" || url == null || pixels == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                thread {
                    val still = runCatching { readVideoStill(url, pixels) }.getOrNull()
                    runOnUiThread { result.success(still) }
                }
            }
        // See lib/features/memories/services/video_shrinker.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "anamarjorie/video_shrinker")
            .setMethodCallHandler { call, result ->
                val from = call.argument<String>("from")
                val to = call.argument<String>("to")
                val bitrate = call.argument<Int>("bitrate")
                if (call.method != "shrink" || from == null || to == null || bitrate == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                runCatching { shrinkVideo(from, to, bitrate) { result.success(it) } }
                    .onFailure { result.success(false) }
            }
        // See lib/features/memories/services/phone_screen.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "anamarjorie/screen")
            .setMethodCallHandler { call, result ->
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
                result.success(null)
            }
    }

    /**
     * Writes the video [from] to [to] as an MP4 that every phone can play: 720 pixels on
     * its shorter side, with normal colours, [bitrate] bits a second. Says if it worked.
     */
    @OptIn(UnstableApi::class)
    private fun shrinkVideo(from: String, to: String, bitrate: Int, done: (Boolean) -> Unit) {
        val encoder = DefaultEncoderFactory.Builder(applicationContext)
            .setRequestedVideoEncoderSettings(
                VideoEncoderSettings.Builder().setBitrate(bitrate).build()
            )
            .build()
        val video = EditedMediaItem.Builder(MediaItem.fromUri(Uri.fromFile(File(from))))
            .setEffects(Effects(emptyList(), listOf(Presentation.createForShortSide(720))))
            .build()
        val film = Composition.Builder(EditedMediaItemSequence.Builder(video).build())
            .setHdrMode(Composition.HDR_MODE_TONE_MAP_HDR_TO_SDR_USING_OPEN_GL)
            .build()
        Transformer.Builder(applicationContext)
            .setVideoMimeType(MimeTypes.VIDEO_H264)
            .setAudioMimeType(MimeTypes.AUDIO_AAC)
            .setEncoderFactory(encoder)
            .addListener(object : Transformer.Listener {
                override fun onCompleted(composition: Composition, exportResult: ExportResult) =
                    done(true)

                override fun onError(
                    composition: Composition,
                    exportResult: ExportResult,
                    exportException: ExportException,
                ) = done(false)
            })
            .build()
            .start(film, to)
    }
}

/** The first picture of a video as a JPEG, and its length in milliseconds. */
private fun readVideoStill(url: String, pixels: Int): Map<String, Any>? {
    val video = MediaMetadataRetriever()
    try {
        video.setDataSource(url, emptyMap())
        val length = video.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
            ?.toLongOrNull() ?: return null
        val frame = MediaMetadataRetriever.OPTION_CLOSEST_SYNC.let {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                video.getScaledFrameAtTime(0, it, pixels, pixels)
            } else {
                video.getFrameAtTime(0, it)
            }
        } ?: return null
        val picture = ByteArrayOutputStream()
        frame.compress(Bitmap.CompressFormat.JPEG, 82, picture)
        return mapOf("picture" to picture.toByteArray(), "length" to length)
    } finally {
        video.release()
    }
}
