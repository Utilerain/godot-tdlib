# Used from https://tdlib.github.io/td/build.html (Language: Other, OS: macOS)
# Dependencies: Homebrew, gperf (brew install gperf), openssl@3 (preinstalled on GitHub macOS runners).
# Builds TDLib for arm64 and x86_64 and merges the dylibs with lipo into a universal
# install in tdlib_macos_universal/.

set -e

OPENSSL_ROOT="$(brew --prefix openssl@3 2>/dev/null || echo /usr/local/opt/openssl@3)"
BUILD_JOBS="${CMAKE_BUILD_PARALLEL_LEVEL:-2}"

cd td
for ARCH in arm64 x86_64; do
  if [ ! -d "build_macos_${ARCH}" ]; then
    mkdir "build_macos_${ARCH}"
  fi
  cd "build_macos_${ARCH}"
  cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES="${ARCH}" \
        -DOPENSSL_ROOT_DIR="$OPENSSL_ROOT" \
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
