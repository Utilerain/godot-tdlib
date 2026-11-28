# Used from https://tdlib.github.io/td/build.html (Language: Other, OS: macOS)
# Dependencies: Homebrew, gperf (brew install gperf), openssl@3 for each architecture
# (preinstalled on GitHub macOS runners; the x86_64 one via Rosetta Homebrew).
# Builds TDLib for arm64 and x86_64 and merges the dylibs with lipo into a universal
# install in tdlib_macos_universal/.

set -e

BUILD_JOBS="${CMAKE_BUILD_PARALLEL_LEVEL:-2}"

# Homebrew's openssl@3 on Apple Silicon is arm64-only, so each TDLib slice is
# linked against its own architecture's OpenSSL: the x86_64 one comes from the
# Rosetta Homebrew (/usr/local). Override with TD_OPENSSL_ROOT_ARM64 /
# TD_OPENSSL_ROOT_X86_64 if needed. OpenSSL is linked statically, so the
# resulting libtdjson carries no runtime dependency on the Homebrew paths.
OPENSSL_ROOT_ARM64="${TD_OPENSSL_ROOT_ARM64:-$(brew --prefix openssl@3 2>/dev/null || echo /opt/homebrew/opt/openssl@3)}"
OPENSSL_ROOT_X86_64="${TD_OPENSSL_ROOT_X86_64:-$(arch -x86_64 /usr/local/bin/brew --prefix openssl@3 2>/dev/null || echo /usr/local/opt/openssl@3)}"
if [ ! -d "$OPENSSL_ROOT_ARM64/lib" ]; then
  echo "Error: no arm64 OpenSSL found at $OPENSSL_ROOT_ARM64 (brew install openssl@3)" >&2
  exit 1
fi
if [ ! -d "$OPENSSL_ROOT_X86_64/lib" ]; then
  echo "Error: no x86_64 OpenSSL found at $OPENSSL_ROOT_X86_64 (arch -x86_64 /usr/local/bin/brew install openssl@3)" >&2
  exit 1
fi
echo "OpenSSL roots: arm64=$OPENSSL_ROOT_ARM64 x86_64=$OPENSSL_ROOT_X86_64"

cd td
for ARCH in arm64 x86_64; do
  if [ "$ARCH" = "arm64" ]; then
    OPENSSL_ROOT="$OPENSSL_ROOT_ARM64"
  else
    OPENSSL_ROOT="$OPENSSL_ROOT_X86_64"
  fi
  if [ ! -d "build_macos_${ARCH}" ]; then
    mkdir "build_macos_${ARCH}"
  fi
  cd "build_macos_${ARCH}"
  cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES="${ARCH}" \
        -DOPENSSL_ROOT_DIR="$OPENSSL_ROOT" -DOPENSSL_USE_STATIC_LIBS=TRUE \
        -DCMAKE_INSTALL_PREFIX:PATH=../../"tdlib_macos_${ARCH}" ..
  cmake --build . --target install --parallel "$BUILD_JOBS"
  cd ..
done

# Assemble the universal install: headers are architecture-independent,
# the dylibs are merged slice-by-slice.
mkdir -p ../tdlib_macos_universal/lib
cp -R ../tdlib_macos_arm64/include ../tdlib_macos_universal/
for DYLIB in ../tdlib_macos_arm64/lib/libtdjson*.dylib; do
  NAME="$(basename "$DYLIB")"
  lipo -create -output "../tdlib_macos_universal/lib/$NAME" \
       "../tdlib_macos_arm64/lib/$NAME" "../tdlib_macos_x86_64/lib/$NAME"
done
cd ..
cd ..
