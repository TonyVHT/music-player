package com.tonyvht.musixflow

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.media.ThumbnailUtils

internal object CoverBitmaps {
    /**
     * How much to reduce an image to cover a square of [size]. A very long one is
     * reduced further, since its other side could exhaust the memory.
     */
    fun sampleSize(width: Int, height: Int, size: Int): Int {
        var sample = Integer.highestOneBit(maxOf(1, minOf(width, height) / size))
        val limit = MAXIMUM_SQUARES * size * size
        while (width.toLong() * height / sample / sample > limit) sample *= 2
        return sample
    }

    /** Decodes an image reduced by [sampleSize]. Null when it is not an image. */
    fun decode(image: ByteArray, size: Int): Bitmap? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(image, 0, image.size, options)
        options.inSampleSize = sampleSize(options.outWidth, options.outHeight, size)
        options.inJustDecodeBounds = false
        return BitmapFactory.decodeByteArray(image, 0, image.size, options)
    }

    /** Crops to a centered, opaque square of at most [size]. */
    fun square(cover: Bitmap, size: Int): Bitmap {
        val side = minOf(size, cover.width, cover.height)
        val square = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        // Transparent covers would let the placeholder show through.
        square.eraseColor(Color.BLACK)
        Canvas(square)
            .drawBitmap(ThumbnailUtils.extractThumbnail(cover, side, side), 0f, 0f, null)
        return square
    }

    /** Room for an image twice as large as needed and twice as long as wide. */
    private const val MAXIMUM_SQUARES = 8L
}
