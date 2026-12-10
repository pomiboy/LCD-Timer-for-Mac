#!/bin/zsh
# 릴리스 빌드 후 LCDTimer.app 번들을 만든다.
# ./build-app.sh --install 로 실행하면 /Applications 에도 설치한다.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
APP="LCDTimer.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/LCDTimer "$APP/Contents/MacOS/LCDTimer"

# 앱 아이콘: 1024px PNG를 그린 뒤 여러 크기로 줄여 .icns로 묶는다.
ICONSET="$(mktemp -d)/AppIcon.iconset"
mkdir -p "$ICONSET"
.build/release/LCDTimer --icon "$ICONSET/icon_512x512@2x.png"
for size in 16 32 128 256 512; do
    sips -z $size $size "$ICONSET/icon_512x512@2x.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    if [[ $double -lt 1024 ]]; then
        sips -z $double $double "$ICONSET/icon_512x512@2x.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
    fi
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$(dirname "$ICONSET")"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>LCD Timer</string>
    <key>CFBundleDisplayName</key><string>LCD Timer</string>
    <key>CFBundleIdentifier</key><string>local.lcdtimer</string>
    <key>CFBundleExecutable</key><string>LCDTimer</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP" >/dev/null
echo "만들어짐: $(pwd)/$APP"

if [[ "${1:-}" == "--install" ]]; then
    pkill -x LCDTimer 2>/dev/null || true
    rm -rf "/Applications/$APP"
    ditto "$APP" "/Applications/$APP"
    touch "/Applications/$APP"   # Finder/Dock 아이콘 캐시 갱신
    rm -rf "$APP"                # 프로젝트 폴더의 사본은 지워서 Spotlight에 두 개 뜨지 않게
    echo "설치됨: /Applications/$APP"
fi
