package com.tonyvht.musixflow

import android.content.Context
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

/**
 * Reports disconnected headphones and speakers, also while the music is paused.
 *
 * `ACTION_AUDIO_BECOMING_NOISY` is not used because some Bluetooth headsets
 * cause it on every call without being disconnected.
 */
internal class AudioOutputEvents(
    context: Context,
    messenger: BinaryMessenger,
) : EventChannel.StreamHandler {
    private val audio = context.getSystemService(AudioManager::class.java)
    private val channel = EventChannel(messenger, "com.tonyvht.musixflow/audio_outputs")
    private var sink: EventChannel.EventSink? = null
    private val callback = object : AudioDeviceCallback() {
        override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>) {
            if (removedDevices.any { it.isSink && it.type !in BUILT_IN }) sink?.success(null)
        }
    }

    init {
        channel.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        if (sink == null) {
            audio.registerAudioDeviceCallback(callback, Handler(Looper.getMainLooper()))
        }
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        audio.unregisterAudioDeviceCallback(callback)
        sink = null
    }

    fun dispose() {
        onCancel(null)
        channel.setStreamHandler(null)
    }

    private companion object {
        /** Outputs of the phone, and the call channel that ends with each call. */
        val BUILT_IN = setOf(
            AudioDeviceInfo.TYPE_BUILTIN_SPEAKER,
            AudioDeviceInfo.TYPE_BUILTIN_SPEAKER_SAFE,
            AudioDeviceInfo.TYPE_BUILTIN_EARPIECE,
            AudioDeviceInfo.TYPE_TELEPHONY,
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_REMOTE_SUBMIX,
        )
    }
}
