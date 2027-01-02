package com.tonyvht.musixflow

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var storageEvents: StorageEvents? = null
    private var audioOutputEvents: AudioOutputEvents? = null
    private var musicAccess: MusicAccess? = null
    private var musicIndex: MusicIndex? = null
    private var artworkReader: ArtworkReader? = null
    private var coverPicker: CoverPicker? = null
    private var trackSharer: TrackSharer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        storageEvents = StorageEvents(applicationContext, messenger)
        audioOutputEvents = AudioOutputEvents(applicationContext, messenger)
        musicAccess = MusicAccess(this, messenger)
        musicIndex = MusicIndex(applicationContext, messenger)
        artworkReader = ArtworkReader(applicationContext, messenger)
        coverPicker = CoverPicker(this, messenger)
        trackSharer = TrackSharer(this, messenger)
    }

    /**
     * Back on the first screen keeps the app open. Flutter would finish the
     * activity, which stops the music.
     */
    override fun popSystemNavigator(): Boolean = moveTaskToBack(true)

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (musicAccess?.onRequestPermissionsResult(requestCode) == true) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    @Deprecated("FlutterActivity offers no replacement")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (coverPicker?.onActivityResult(requestCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        storageEvents?.dispose()
        storageEvents = null
        audioOutputEvents?.dispose()
        audioOutputEvents = null
        musicAccess?.dispose()
        musicAccess = null
        musicIndex?.dispose()
        musicIndex = null
        artworkReader?.dispose()
        artworkReader = null
        coverPicker?.dispose()
        coverPicker = null
        trackSharer?.dispose()
        trackSharer = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
