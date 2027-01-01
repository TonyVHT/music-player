package com.tonyvht.musixflow

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.util.concurrent.Executors

/** Returns a reduced copy of one image picked in the system's own screen. */
internal class CoverPicker(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "com.tonyvht.musixflow/cover_picker")
    private val executor = Executors.newSingleThreadExecutor()
    private var pendingPick: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
        pendingPick = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "pick") return result.notImplemented()
        if (pendingPick != null) return result.error("pick_in_progress", null, null)
        // Both screens grant access to the picked image only.
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Intent(MediaStore.ACTION_PICK_IMAGES)
        } else {
            Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
        }.setType("image/*")
        try {
            pendingPick = result
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_CODE)
        } catch (_: ActivityNotFoundException) {
            pendingPick = null
            result.error("picker_unavailable", null, null)
        }
    }

    /** Returns whether the result belonged to this request. */
    fun onActivityResult(requestCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pendingPick ?: return true
        pendingPick = null
        val image = data?.data
        if (image == null) {
            result.success(null)
            return true
        }
        executor.execute {
            val cover = try {
                copy(image)
            } catch (_: IOException) {
                null
            } catch (_: SecurityException) {
                null
            }
            if (cover == null) {
                result.error("image_unavailable", null, null)
            } else {
                result.success(cover)
            }
        }
        return true
    }

    private fun copy(image: Uri): ByteArray? {
        val decoded = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            decode(image)
        } else {
            decodeLegacy(image)
        } ?: return null
        return ByteArrayOutputStream()
            .also {
                CoverBitmaps.square(decoded, SIZE).compress(Bitmap.CompressFormat.JPEG, 90, it)
            }
            .toByteArray()
    }

    @RequiresApi(Build.VERSION_CODES.P)
    private fun decode(image: Uri): Bitmap =
        ImageDecoder.decodeBitmap(
            ImageDecoder.createSource(activity.contentResolver, image),
        ) { decoder, info, _ ->
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            decoder.setTargetSampleSize(
                CoverBitmaps.sampleSize(info.size.width, info.size.height, SIZE),
            )
        }

    /** Before Android 9, decoding ignores the rotation stored by the camera. */
    private fun decodeLegacy(image: Uri): Bitmap? {
        val bytes = activity.contentResolver.openInputStream(image)?.use { it.readBytes() }
            ?: return null
        val decoded = CoverBitmaps.decode(bytes, SIZE) ?: return null
        val rotation = when (
            ExifInterface(ByteArrayInputStream(bytes))
                .getAttributeInt(ExifInterface.TAG_ORIENTATION, 0)
        ) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> return decoded
        }
        return Bitmap.createBitmap(
            decoded, 0, 0, decoded.width, decoded.height,
            Matrix().apply { postRotate(rotation) }, false,
        )
    }

    private companion object {
        const val REQUEST_CODE = 4202
        const val SIZE = 1080
    }
}
