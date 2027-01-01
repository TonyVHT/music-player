package com.tonyvht.musixflow

import android.content.ContentResolver
import android.content.ContentUris
import android.content.Context
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.storage.StorageManager
import android.provider.MediaStore
import android.provider.MediaStore.Audio.Media
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.IOException
import java.util.Locale

/**
 * Reads the audio rows of MediaStore, one page at a time and off the main
 * thread. It never opens or changes the files.
 */
internal class MusicIndex(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val resolver: ContentResolver = context.contentResolver
    private val channel = MethodChannel(
        messenger,
        "com.tonyvht.musixflow/music_index",
        StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue(),
    )

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() = channel.setMethodCallHandler(null)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "volumes" -> result.success(volumes())
                "tracks" -> result.success(
                    tracks(
                        volume = call.argument<String>("volume")!!,
                        after = call.argument<Number>("after")!!.toLong(),
                        limit = call.argument<Int>("limit")!!,
                    ),
                )
                else -> result.notImplemented()
            }
        } catch (_: SecurityException) {
            result.error("access_denied", null, null)
        } catch (_: IllegalArgumentException) {
            // MediaStore rejects a volume that was ejected meanwhile.
            result.error("index_unavailable", null, null)
        } catch (_: IllegalStateException) {
            result.error("index_unavailable", null, null)
        } catch (_: IOException) {
            result.error("index_unavailable", null, null)
        }
    }

    private fun volumes(): List<Map<String, Any>> {
        val isIndexing = isIndexing()
        return mountedVolumes().map { volume ->
            val version = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                MediaStore.getVersion(context, volume)
            } else {
                MediaStore.getVersion(context)
            }
            mapOf("id" to volume, "version" to version, "indexing" to isIndexing)
        }
    }

    /** Uses the names Android 10 gave to volumes, on every version. */
    private fun mountedVolumes(): List<String> {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            return MediaStore.getExternalVolumeNames(context).toList()
        }
        return context.getSystemService(StorageManager::class.java).storageVolumes
            .filter {
                it.state == Environment.MEDIA_MOUNTED ||
                    it.state == Environment.MEDIA_MOUNTED_READ_ONLY
            }
            .mapNotNull { if (it.isPrimary) PRIMARY_VOLUME else it.uuid?.lowercase(Locale.ROOT) }
    }

    private fun isIndexing(): Boolean =
        resolver.query(
            MediaStore.getMediaScannerUri(),
            arrayOf(MediaStore.MEDIA_SCANNER_VOLUME),
            null,
            null,
            null,
        )?.use { cursor ->
            cursor.moveToFirst() && cursor.getString(0).let { it != null && it != "internal" }
        } ?: false

    private fun tracks(volume: String, after: Long, limit: Int): List<Map<String, Any?>> {
        val usesVolumeUris = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q
        val hasExtendedTags = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
        val collection =
            if (usesVolumeUris) Media.getContentUri(volume) else Media.EXTERNAL_CONTENT_URI
        val projection = buildList {
            addAll(BASE_COLUMNS)
            if (usesVolumeUris) add(Media.RELATIVE_PATH) else add(DATA_COLUMN)
            if (hasExtendedTags) {
                add(Media.ALBUM_ARTIST)
                add(Media.GENRE)
            }
        }.toTypedArray()
        val root = if (usesVolumeUris) null else volumeRoot(volume)
        val selection = SELECTION + if (root == null) "" else PATH_SELECTION
        val arguments = buildList {
            add(after.toString())
            add(MINIMUM_DURATION_MILLISECONDS.toString())
            if (root != null) {
                add(root)
                // The character after '/', so the range covers the whole folder.
                add(root.dropLast(1) + '0')
            }
        }.toTypedArray()

        val rows = query(collection, projection, selection, arguments, limit).use { cursor ->
            buildList {
                while (size < limit && cursor.moveToNext()) {
                    val id = cursor.getLong(cursor.getColumnIndexOrThrow(Media._ID))
                    val name = cursor.text(Media.DISPLAY_NAME).orEmpty()
                    add(
                        mutableMapOf(
                            "id" to id,
                            "uri" to ContentUris.withAppendedId(collection, id).toString(),
                            "path" to if (root == null) {
                                cursor.text(Media.RELATIVE_PATH).orEmpty().removePrefix("/") + name
                            } else {
                                cursor.text(DATA_COLUMN).orEmpty().removePrefix(root)
                            },
                            "title" to cursor.text(Media.TITLE),
                            "artist" to cursor.text(Media.ARTIST),
                            "album" to cursor.text(Media.ALBUM),
                            "albumArtist" to
                                if (hasExtendedTags) cursor.text(Media.ALBUM_ARTIST) else null,
                            "genre" to if (hasExtendedTags) cursor.text(Media.GENRE) else null,
                            "durationMilliseconds" to
                                cursor.getLong(cursor.getColumnIndexOrThrow(DURATION_COLUMN)),
                            "trackNumber" to
                                cursor.getInt(cursor.getColumnIndexOrThrow(Media.TRACK)),
                            "addedAtSeconds" to
                                cursor.getLong(cursor.getColumnIndexOrThrow(Media.DATE_ADDED)),
                            "modifiedAtSeconds" to
                                cursor.getLong(cursor.getColumnIndexOrThrow(Media.DATE_MODIFIED)),
                            "sizeBytes" to
                                cursor.getLong(cursor.getColumnIndexOrThrow(Media.SIZE)),
                        ),
                    )
                }
            }
        }
        if (!hasExtendedTags && rows.isNotEmpty()) {
            val genres = legacyGenres(rows.first()["id"] as Long, rows.last()["id"] as Long)
            rows.forEach { it["genre"] = genres[it["id"]] }
        }
        return rows
    }

    private fun query(
        collection: Uri,
        projection: Array<String>,
        selection: String,
        arguments: Array<String>,
        limit: Int,
    ): Cursor {
        val cursor = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val options = Bundle().apply {
                putString(ContentResolver.QUERY_ARG_SQL_SELECTION, selection)
                putStringArray(ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS, arguments)
                putString(ContentResolver.QUERY_ARG_SQL_SORT_ORDER, Media._ID)
                putInt(ContentResolver.QUERY_ARG_LIMIT, limit)
            }
            resolver.query(collection, projection, options, null)
        } else {
            // Android 11 is the first version whose MediaStore accepts a limit.
            resolver.query(
                collection, projection, selection, arguments, "${Media._ID} LIMIT $limit",
            )
        }
        return cursor ?: throw IOException()
    }

    /** Before Android 11, genres are only stored as lists of their members. */
    private fun legacyGenres(firstId: Long, lastId: Long): Map<Any?, String> {
        val genres = mutableMapOf<Any?, String>()
        val genreColumns =
            arrayOf(MediaStore.Audio.Genres._ID, MediaStore.Audio.Genres.NAME)
        val genreCursor = resolver.query(
            MediaStore.Audio.Genres.EXTERNAL_CONTENT_URI, genreColumns, null, null, null,
        ) ?: throw IOException()
        genreCursor.use {
            while (it.moveToNext()) {
                val name = it.getString(1) ?: continue
                val members = resolver.query(
                    MediaStore.Audio.Genres.Members.getContentUri("external", it.getLong(0)),
                    arrayOf(MediaStore.Audio.Genres.Members.AUDIO_ID),
                    "${MediaStore.Audio.Genres.Members.AUDIO_ID} BETWEEN ? AND ?",
                    arrayOf(firstId.toString(), lastId.toString()),
                    null,
                ) ?: throw IOException()
                members.use { member ->
                    while (member.moveToNext()) genres[member.getLong(0)] = name
                }
            }
        }
        return genres
    }

    private fun volumeRoot(volume: String): String =
        if (volume == PRIMARY_VOLUME) {
            @Suppress("DEPRECATION")
            Environment.getExternalStorageDirectory().path + "/"
        } else {
            "/storage/${volume.uppercase(Locale.ROOT)}/"
        }

    private fun Cursor.text(column: String): String? = getString(getColumnIndexOrThrow(column))

    private companion object {
        const val PRIMARY_VOLUME = "external_primary"
        const val MINIMUM_DURATION_MILLISECONDS = 30_000

        // Public constants for these existed later than Android 8, or are
        // deprecated although older versions have no replacement.
        const val DURATION_COLUMN = "duration"
        const val DATA_COLUMN = "_data"

        val BASE_COLUMNS = listOf(
            Media._ID,
            Media.DISPLAY_NAME,
            Media.TITLE,
            Media.ARTIST,
            Media.ALBUM,
            DURATION_COLUMN,
            Media.TRACK,
            Media.DATE_ADDED,
            Media.DATE_MODIFIED,
            Media.SIZE,
        )
        const val SELECTION = "${Media._ID} > ? AND $DURATION_COLUMN >= ?" +
            " AND ${Media.IS_RINGTONE} IS NOT 1" +
            " AND ${Media.IS_NOTIFICATION} IS NOT 1" +
            " AND ${Media.IS_ALARM} IS NOT 1"
        const val PATH_SELECTION = " AND $DATA_COLUMN >= ? AND $DATA_COLUMN < ?"
    }
}
