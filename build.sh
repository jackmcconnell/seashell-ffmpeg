#!/bin/zsh
# Builds the FFmpeg libraries Seashell uses to read formats macOS can't (Ogg Vorbis, Opus, WMA, Musepack, DSD, APE…),
# from the unmodified FFmpeg source in this folder. Decoders and demuxers, plus the MP4/iPod muxer (to add chapters to
# combined audiobooks without re-encoding). LGPL only (no GPL or non-free parts), shared libraries, universal
# (arm64 + x86_64), macOS 12 or later.
#
#   ./build.sh [output folder]   (default: ./out; Seashell's own build passes its Vendor/FFmpeg folder)
#
# Output: <output folder>/{include,lib,COPYING.LGPLv2.1,VERSION}; lib holds universal .dylibs with @rpath install names.
set -euo pipefail
VERSION=9.0.3
# SHA-256 of ffmpeg-$VERSION.tar.xz, the release from ffmpeg.org/releases. Update together with VERSION.
SHA256=ca9648b3add91f598ae8fecdddc18d8e58adc210efff22fd14a3ed39664aa7da
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-$HERE/out}"
[[ "$OUT" = /* ]] || OUT="$PWD/$OUT"
WORK="${TMPDIR:-/tmp}/seashell-ffmpeg-build"
rm -rf "$WORK" && mkdir -p "$WORK"
cd "$WORK"
echo "$SHA256  $HERE/ffmpeg-$VERSION.tar.xz" | shasum -a 256 -c - || { echo "ffmpeg-$VERSION.tar.xz doesn't match the expected checksum"; exit 1; }
mkdir src && tar -xf "$HERE/ffmpeg-$VERSION.tar.xz" -C src --strip-components 1

# Only what Seashell reads (each file is opened with the demuxer for its extension), plus mov to read back the AAC
# file a combined audiobook's chapters are added to. Every extra demuxer or decoder is more code a malicious file
# could reach. Matroska can carry AAC, AC-3, FLAC, MP3, Opus or Vorbis.
DECODERS="aac,aac_latm,ac3,eac3,alac,flac,mp1,mp2,mp3,mp3float,opus,vorbis,wmav1,wmav2,wmapro,wmalossless,mpc7,mpc8,ape,wavpack,tta,dsd_lsbf,dsd_msbf,dsd_lsbf_planar,dsd_msbf_planar"
DEMUXERS="ogg,asf,mpc,mpc8,ape,dsf,iff,wv,tta,matroska,mov"
PARSERS="vorbis,opus,mpegaudio,aac,ac3,flac"
MUXERS="ipod"

for ARCH in arm64 x86_64; do
  mkdir "build-$ARCH" && cd "build-$ARCH"
  ../src/configure --prefix="$WORK/install-$ARCH" \
    --enable-cross-compile --target-os=darwin --arch=$ARCH --cc="clang -arch $ARCH" \
    --extra-cflags="-mmacosx-version-min=12.0" --extra-ldflags="-mmacosx-version-min=12.0" \
    --install-name-dir='@rpath' \
    --disable-everything --disable-programs --disable-doc --disable-network --disable-autodetect \
    --disable-avdevice --disable-avfilter --disable-swscale --disable-x86asm \
    --enable-shared --disable-static --enable-swresample \
    --enable-protocol=file --enable-decoder=$DECODERS --enable-demuxer=$DEMUXERS --enable-parser=$PARSERS --enable-muxer=$MUXERS \
    > configure.log
  make -j"$(sysctl -n hw.ncpu)" > make.log 2>&1
  make install > install.log 2>&1
  cd ..
done

rm -rf "$OUT" && mkdir -p "$OUT/lib"
cp -R "$WORK/install-arm64/include" "$OUT/include"
for LIB in libavformat libavcodec libavutil libswresample; do
  REAL=$(cd "$WORK/install-arm64/lib" && ls $LIB.*.dylib | grep -E "^$LIB\.[0-9]+\.dylib$")
  lipo -create "$WORK/install-arm64/lib/$REAL" "$WORK/install-x86_64/lib/$REAL" -output "$OUT/lib/$REAL"
  ln -sf "$REAL" "$OUT/lib/$LIB.dylib"
done
cp src/COPYING.LGPLv2.1 "$OUT/COPYING.LGPLv2.1"
echo "FFmpeg $VERSION" > "$OUT/VERSION"
echo "Built into $OUT"
ls -la "$OUT/lib"
