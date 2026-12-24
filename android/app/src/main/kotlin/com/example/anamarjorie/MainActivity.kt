package com.example.anamarjorie

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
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
