package com.tonyvht.musixflow

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.storage.StorageManager
import android.os.storage.StorageVolume
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import java.util.Locale

/** Observes removable media; it never scans, opens or changes music files. */
internal class StorageEvents(
    private val context: Context,
    messenger: BinaryMessenger,
) : EventChannel.StreamHandler {
    private val channel = EventChannel(messenger, "com.tonyvht.musixflow/storage")
    private var sink: EventChannel.EventSink? = null
    private var registered = false
    private val knownRoots = mutableMapOf<String, String>()
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val volume = storageVolume(intent)
            if (volume != null && !volume.isRemovable) return
            val available = intent.action == Intent.ACTION_MEDIA_MOUNTED
            emit(volume, intent.data, available)
        }
    }

    init {
        channel.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_MEDIA_EJECT)
            addAction(Intent.ACTION_MEDIA_REMOVED)
            addAction(Intent.ACTION_MEDIA_BAD_REMOVAL)
            addAction(Intent.ACTION_MEDIA_UNMOUNTED)
            addAction(Intent.ACTION_MEDIA_UNMOUNTABLE)
            addAction(Intent.ACTION_MEDIA_SHARED)
            addAction(Intent.ACTION_MEDIA_MOUNTED)
            addDataScheme("file")
        }
        try {
            if (!registered) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
                } else {
                    context.registerReceiver(receiver, filter)
                }
                registered = true
            }
            val manager = context.getSystemService(StorageManager::class.java)
            manager.storageVolumes.filter { it.isRemovable }.forEach { volume ->
                val readable = volume.state == Environment.MEDIA_MOUNTED ||
                    volume.state == Environment.MEDIA_MOUNTED_READ_ONLY
                emit(volume, null, readable)
            }
        } catch (_: SecurityException) {
            events.error("storage_monitor_unavailable", "Storage monitoring is unavailable", null)
        }
    }

    override fun onCancel(arguments: Any?) {
        if (registered) {
            context.unregisterReceiver(receiver)
            registered = false
        }
        sink = null
    }

    fun dispose() {
        onCancel(null)
        channel.setStreamHandler(null)
    }

    private fun emit(volume: StorageVolume?, eventRoot: Uri?, available: Boolean) {
        val directory = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            volume?.directory?.let { Uri.fromFile(it) }
        } else null
        val root = eventRoot ?: directory
        val mediaStoreId = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            volume?.mediaStoreVolumeName
        } else null
        val rootKey = root?.toString()?.trimEnd('/')
        val id = (mediaStoreId ?: volume?.uuid)?.lowercase(Locale.ROOT)
            ?: rootKey?.let { knownRoots[it] }
            ?: root?.let { "root:$it" }
            ?: return
        if (rootKey != null) knownRoots[rootKey] = id
        sink?.success(mapOf("id" to id, "root" to root?.toString(), "available" to available))
    }

    private fun storageVolume(intent: Intent): StorageVolume? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(StorageVolume.EXTRA_STORAGE_VOLUME, StorageVolume::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(StorageVolume.EXTRA_STORAGE_VOLUME)
        }
}
