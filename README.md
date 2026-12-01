# FFmpeg for Seashell

[Seashell](https://getseashell.app), a Mac app for syncing iPods, uses libraries from the
[FFmpeg](https://ffmpeg.org) project under the GNU Lesser General Public License version 2.1 (LGPLv2.1). This
repository holds the FFmpeg source code those libraries are built from, and the script that builds them.

| Seashell | FFmpeg | Source |
| --- | --- | --- |
| 1.0 and later | 9.0.3 | [ffmpeg-9.0.3.tar.xz](ffmpeg-9.0.3.tar.xz) |
| 0.9.2 (beta) | 9.0.2 | [ffmpeg-9.0.2.tar.xz](ffmpeg-9.0.2.tar.xz) |

## What's here

- `ffmpeg-9.0.3.tar.xz`: the FFmpeg 9.0.3 release, exactly as published at
  [ffmpeg.org/releases](https://ffmpeg.org/releases/) (checked against FFmpeg's release signature, key
  FCF986EA15E6E293A5644F10B4322F04D67658D8). It isn't modified in any way. SHA-256:
  `ca9648b3add91f598ae8fecdddc18d8e58adc210efff22fd14a3ed39664aa7da`
- `ffmpeg-9.0.2.tar.xz`: the FFmpeg 9.0.2 release, unmodified, for the 0.9.2 beta. SHA-256:
  `8c3850283eb25fa026482078a04051e0be17347b09ef81a0849bec15a96e002e`
- `build.sh`: how the libraries are built, with the configure options used.
- `COPYING.LGPLv2.1`: the license, from the FFmpeg source.

## How the libraries are built

Seashell includes four FFmpeg libraries, unmodified, as separate shared libraries in the app (`Contents/Frameworks`):
libavformat, libavcodec, libavutil and libswresample. They're built with only the decoders and demuxers Seashell
needs to read audio formats macOS can't (Ogg Vorbis, Opus, WMA, Musepack, DSD, Monkey's Audio, WavPack and TTA), plus
the MP4 muxer. No GPL or non-free parts are enabled.

To build them yourself on a Mac with the Xcode command-line tools:

```bash
./build.sh
```

The libraries go in `out/lib`, universal (Apple silicon and Intel), for macOS 12 or later. Because they're separate
libraries, you can replace them in a copy of Seashell with your own build of the same FFmpeg version (with the same names), and
then re-sign the app.

## License

FFmpeg is licensed under the [GNU Lesser General Public License version 2.1](COPYING.LGPLv2.1) or later. FFmpeg is a
trademark of Fabrice Bellard, originator of the FFmpeg project. The build script and this README are by Made with Fuel
Ltd. and can be used under the same license.
