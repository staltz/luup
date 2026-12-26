#!/bin/sh
# Builds build/Luup.clap for macOS on Apple silicon. `./build.sh install` also copies it to the
# folder where hosts look for your own CLAP plugins.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"

bundle=build/Luup.clap
rm -rf "$bundle"
mkdir -p "$bundle/Contents/MacOS"

blood build luup --release --emit staticlib --rt-prefix luup_rt -o build/libluup.a
clang -bundle -O2 -Wall -mmacosx-version-min=15.0 -Wl,-exported_symbol,_clap_entry \
  -o "$bundle/Contents/MacOS/Luup" native/entry.c build/libluup.a

printf 'BNDL????' > "$bundle/Contents/PkgInfo"
cat > "$bundle/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>Luup</string>
  <key>CFBundleIdentifier</key><string>com.staltz.luup</string>
  <key>CFBundleName</key><string>Luup</string>
  <key>CFBundlePackageType</key><string>BNDL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>0.1.0</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
</dict>
</plist>
PLIST
codesign --force --sign - "$bundle"
echo "Built $bundle"

if [ "${1:-}" = install ]; then
  dest="$HOME/Library/Audio/Plug-Ins/CLAP"
  mkdir -p "$dest"
  rm -rf "$dest/Luup.clap"
  cp -R "$bundle" "$dest/"
  echo "Installed to $dest/Luup.clap"
fi
