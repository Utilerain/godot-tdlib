# TdLib

Pre-built packages for working with the TdLib library. The build is performed in a standard way.

## Build

### Windows-x86-64

Here is complete instruction for TDLib binaries building:

* Note that Windows Subsystem for Linux (WSL) and Cygwin are not Windows environments, so you need to use instructions for Linux for them instead.
* Download and install [Microsoft Visual Studio](https://visualstudio.microsoft.com/vs/community/). Enable C++ support while installing.
* Download and install [CMake](https://cmake.org/download/); choose "Add CMake to the system PATH" option while installing.
* Download and install [Git](https://git-scm.com/install/windows).
* Download and unpack [PHP](https://windows.php.net/download). Add the path to php.exe to the PATH environment variable.
* Close and re-open **PowerShell** if the PATH environment variable was changed.

After that you can start building with script:
```powershell
.\build.ps1
```

### Linux-x86-64

Here is complete instruction for TDLib binaries building:

* Install Git, g++ >= 4.9.2, make, CMake >= 3.10, OpenSSL-dev, zlib-dev, gperf, PHP using your package manager.
* Start this script:
```
sh ./build.sh
```

### macOS

Here is complete instruction for TDLib binaries building:

* Install [Homebrew](https://brew.sh/), then run `brew install gperf openssl@3`.
* The x86_64 slice needs x86_64 OpenSSL from the Rosetta Homebrew: `arch -x86_64 /usr/local/bin/brew install openssl@3`.
* Start this script:
```
sh ./build_macos.sh
```
The script builds arm64 and x86_64 variants (each statically linked against its own architecture's OpenSSL) and installs the universal result (merged with `lipo`) into `tdlib_macos_universal/`.

### Android

Here is complete instruction for TDLib binaries building:
* Recommended install and use Docker for complete build. Or check [README.md](./tdlib_android/README.md) for build this manually
* Start this script:
```
sh ./build_android.sh
```

## Documentation

For more information, visit the [TdLib GitHub repository](https://github.com/tdlib/td).