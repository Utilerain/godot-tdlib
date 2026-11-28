# Used from https://tdlib.github.io/td/build.html (Language: Other, OS: macOS)
# Dependencies: Homebrew, gperf (brew install gperf), openssl@3 (preinstalled on GitHub macOS runners).
# Builds TDLib for arm64 and x86_64 and merges the dylibs with lipo into a universal
# install in tdlib_macos_universal/.

set -e

BUILD_JOBS="${CMAKE_BUILD_PARALLEL_LEVEL:-2}"
OPENSSL_VERSION="${TD_OPENSSL_VERSION:-3.5.9}"

# Homebrew's openssl@3 on Apple Silicon is arm64-only (its Rosetta Homebrew is
# no longer supported), so the x86_64 slice links against OpenSSL built from
# source. Both slices link OpenSSL statically, so the resulting libtdjson
# carries no runtime dependency on the build machine. Override the roots with
# TD_OPENSSL_ROOT_ARM64 / TD_OPENSSL_ROOT_X86_64 if needed.
OPENSSL_ROOT_ARM64="${TD_OPENSSL_ROOT_ARM64:-$(brew --prefix openssl@3 2>/dev/null || echo /opt/homebrew/opt/openssl@3)}"
if [ ! -d "$OPENSSL_ROOT_ARM64/lib" ]; then
  echo "Error: no arm64 OpenSSL found at $OPENSSL_ROOT_ARM64 (brew install openssl@3)" >&2
  exit 1
fi
OPENSSL_ROOT_X86_64="${TD_OPENSSL_ROOT_X86_64:-$PWD/openssl_x86_64}"
if [ ! -d "$OPENSSL_ROOT_X86_64/lib" ]; then
  echo "Building OpenSSL ${OPENSSL_VERSION} for x86_64..."
  curl -fsSLO "https://github.com/openssl/openssl/releases/download/openssl-${OPENSSL_VERSION}/openssl-${OPENSSL_VERSION}.tar.gz"
  tar xf "openssl-${OPENSSL_VERSION}.tar.gz"
  (cd "openssl-${OPENSSL_VERSION}" && \
    ./Configure darwin64-x86_64 no-shared \
                --prefix="$OPENSSL_ROOT_X86_64" --openssldir="$OPENSSL_ROOT_X86_64/etc/ssl" && \
    make -j"$BUILD_JOBS" && \
    make install_sw)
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
