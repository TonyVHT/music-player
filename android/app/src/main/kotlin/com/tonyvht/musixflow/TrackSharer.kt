package com.tonyvht.musixflow

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Hands one song to the app picked in the system's share sheet. */
internal class TrackSharer(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "com.tonyvht.musixflow/track_sharer")

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() = channel.setMethodCallHandler(null)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "share") return result.notImplemented()
        val song = call.argument<String>("uri")?.let(Uri::parse)
        // Only songs from the system's index, never another file of the app.
        if (song?.scheme != ContentResolver.SCHEME_CONTENT ||
            song.authority != MediaStore.AUTHORITY
        ) {
            return result.error("unavailable", null, null)
        }
        try {
            // The index has no type for a song that is gone.
            val type = activity.contentResolver.getType(song)
                ?: return result.error("unavailable", null, null)
            val send = Intent(Intent.ACTION_SEND)
                .setType(type)
                .putExtra(Intent.EXTRA_STREAM, song)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            send.clipData = ClipData.newRawUri(null, song)
            activity.startActivity(Intent.createChooser(send, null))
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("unavailable", null, null)
        } catch (_: SecurityException) {
            result.error("unavailable", null, null)
        }
    }
}
