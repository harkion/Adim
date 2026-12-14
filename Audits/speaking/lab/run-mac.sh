#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
lab=$(mktemp -d)
trap 'rm -rf "$lab"' EXIT
app="$lab/AdimSpeechLab.app"
mkdir -p "$app/Contents/MacOS"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>AdimSpeechLab</string>
<key>CFBundleIdentifier</key><string>com.adim.offlinespeechlab</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>Adım yalnızca dört yapay ses örneğini bu Mac üzerinde sınar. Mikrofon kullanılmaz.</string>
</dict></plist>
PLIST
probe="$app/Contents/MacOS/AdimSpeechLab"
swiftc -module-cache-path "$lab/cache" Models.swift Audits/speaking/lab/Probe.swift -o "$probe"
codesign --sign - "$app"
"$probe" control
"$probe" apple "$@"
