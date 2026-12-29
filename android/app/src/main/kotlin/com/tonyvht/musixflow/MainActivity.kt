package com.tonyvht.musixflow

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var storageEvents: StorageEvents? = null
    private var musicAccess: MusicAccess? = null
    private var musicIndex: MusicIndex? = null
    private var artworkReader: ArtworkReader? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        storageEvents = StorageEvents(applicationContext, messenger)
        musicAccess = MusicAccess(this, messenger)
        musicIndex = MusicIndex(applicationContext, messenger)
        artworkReader = ArtworkReader(applicationContext, messenger)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (musicAccess?.onRequestPermissionsResult(requestCode) == true) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        storageEvents?.dispose()
        storageEvents = null
        musicAccess?.dispose()
        musicAccess = null
        musicIndex?.dispose()
        musicIndex = null
        artworkReader?.dispose()
        artworkReader = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
