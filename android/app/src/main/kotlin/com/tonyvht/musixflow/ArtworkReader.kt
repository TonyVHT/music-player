package com.tonyvht.musixflow

import android.content.ContentResolver
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.media.MediaMetadataRetriever
import android.media.ThumbnailUtils
import android.net.Uri
import android.os.Build
import android.util.Size
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.FileNotFoundException
import java.io.IOException
import java.nio.ByteBuffer
import java.util.concurrent.Executors

/** Reads the covers of audio files without changing them. */
internal class ArtworkReader(
    context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val resolver: ContentResolver = context.contentResolver
    private val channel = MethodChannel(messenger, "com.tonyvht.musixflow/artwork")

    // Few enough to leave the processor to audio and scrolling.
    private val executor = Executors.newFixedThreadPool(3)

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "load") return result.notImplemented()
        val track = Uri.parse(call.argument<String>("uri")!!)
        val size = call.argument<Int>("size")!!
        executor.execute {
            try {
                result.success(load(track, size)?.let { encode(it, size) })
            } catch (_: SecurityException) {
                result.error("unavailable", null, null)
            } catch (_: IOException) {
                result.error("unavailable", null, null)
            }
        }
    }

    /**
     * The system keeps small covers on disk, and also finds images stored next
     * to the file. They are too small for the player, which prefers the original.
     */
    private fun load(track: Uri, size: Int): Bitmap? =
        if (size <= LARGEST_THUMBNAIL) {
            systemThumbnail(track, size) ?: embeddedCover(track, size)
        } else {
            embeddedCover(track, size) ?: systemThumbnail(track, size)
        }

    private fun systemThumbnail(track: Uri, size: Int): Bitmap? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        return try {
            resolver.loadThumbnail(track, Size(size, size), null)
        } catch (_: IOException) {
            // Also how the system reports a file without a cover.
            null
        }
    }

    private fun embeddedCover(track: Uri, size: Int): Bitmap? {
        val descriptor =
            resolver.openFileDescriptor(track, "r") ?: throw FileNotFoundException()
        val picture = descriptor.use {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(it.fileDescriptor)
                retriever.embeddedPicture
            } catch (_: RuntimeException) {
                // The system cannot parse this file.
                null
            } finally {
                retriever.release()
            }
        } ?: return null

        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(picture, 0, picture.size, options)
        options.inSampleSize = maxOf(1, minOf(options.outWidth, options.outHeight) / size)
        options.inJustDecodeBounds = false
        return BitmapFactory.decodeByteArray(picture, 0, picture.size, options)
    }

    /** Crops to a centered square of at most [size] and returns its RGBA pixels. */
    private fun encode(cover: Bitmap, size: Int): Map<String, Any> {
        val side = minOf(size, cover.width, cover.height)
        // Transparent covers would let the placeholder show through.
        val square = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        square.eraseColor(Color.BLACK)
        Canvas(square)
            .drawBitmap(ThumbnailUtils.extractThumbnail(cover, side, side), 0f, 0f, null)
        val pixels = ByteBuffer.allocate(square.byteCount)
        square.copyPixelsToBuffer(pixels)
        return mapOf("size" to side, "pixels" to pixels.array())
    }

    private companion object {
        const val LARGEST_THUMBNAIL = 320
    }
}
