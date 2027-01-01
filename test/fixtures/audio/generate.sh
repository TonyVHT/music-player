#!/bin/sh
# Writes the audio fixtures: a generated tone in each format of the matrix in
# docs/audio-formats.md. Needs ffmpeg with libmp3lame, libopus, and libvorbis.
cd "$(dirname "$0")" || exit 1

tone() {
  ffmpeg -nostdin -loglevel error -y -f lavfi \
    -i 'sine=frequency=440:sample_rate=48000:duration=0.2' \
    -map_metadata -1 -fflags +bitexact -flags:a +bitexact "$@"
}

tone -c:a libmp3lame -b:a 64k mp3.mp3
tone -c:a flac flac.flac
tone -c:a alac alac.m4a
tone -c:a aac -b:a 64k aac.m4a
tone -c:a aac -b:a 64k -f adts adts.aac
tone -c:a libopus -b:a 32k -f ogg opus.ogg
tone -c:a libvorbis vorbis.ogg
tone -c:a pcm_s16le -ar 8000 wav.wav

# Video without audio, in a container that is also used for music.
ffmpeg -nostdin -loglevel error -y -f lavfi -i 'color=size=16x16:duration=0.1' \
  -map_metadata -1 -fflags +bitexact -flags:v +bitexact \
  -c:v mpeg4 -f mp4 video.m4a
