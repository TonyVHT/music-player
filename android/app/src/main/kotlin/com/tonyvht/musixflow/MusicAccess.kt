package com.tonyvht.musixflow

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Requests the audio-only read permission and reports its state. */
internal class MusicAccess(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "com.tonyvht.musixflow/music_access")
    private var pendingRequest: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "check" -> result.success(if (isGranted) GRANTED else DENIED)
            "request" -> request(result)
            "openSettings" -> openSettings(result)
            else -> result.notImplemented()
        }
    }

    /** Returns whether the result belonged to this request. */
    fun onRequestPermissionsResult(requestCode: Int): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val access = when {
            isGranted -> GRANTED
            // After a refusal, Android stops offering a rationale once it will
            // no longer show its dialog.
            activity.shouldShowRequestPermissionRationale(permission) -> DENIED
            else -> BLOCKED
        }
        pendingRequest?.success(access)
        pendingRequest = null
        return true
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pendingRequest = null
    }

    private val isGranted: Boolean
        get() = activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private fun request(result: MethodChannel.Result) {
        when {
            isGranted -> result.success(GRANTED)
            pendingRequest != null -> result.error("request_in_progress", null, null)
            else -> {
                pendingRequest = result
                activity.requestPermissions(arrayOf(permission), REQUEST_CODE)
            }
        }
    }

    private fun openSettings(result: MethodChannel.Result) {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", activity.packageName, null),
        )
        try {
            activity.startActivity(intent)
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("settings_unavailable", null, null)
        }
    }

    private companion object {
        const val REQUEST_CODE = 4201
        const val GRANTED = "granted"
        const val DENIED = "denied"
        const val BLOCKED = "blocked"

        val permission =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                Manifest.permission.READ_MEDIA_AUDIO
            } else {
                Manifest.permission.READ_EXTERNAL_STORAGE
            }
    }
}
