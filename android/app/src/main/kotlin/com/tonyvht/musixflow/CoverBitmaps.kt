package com.tonyvht.musixflow

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.media.ThumbnailUtils

internal object CoverBitmaps {
    /**
     * Decodes an image at no more than about twice [size], so a very large one
     * does not exhaust the memory. Null when it is not an image.
     */
    fun decode(image: ByteArray, size: Int): Bitmap? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(image, 0, image.size, options)
        options.inSampleSize = maxOf(1, minOf(options.outWidth, options.outHeight) / size)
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
}
