#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"

# A release is always assembled from an empty directory, never over a previous bundle.
mode=${1:-dev}
dest=${2:-$PWD}
scratch=${BUILD_SCRATCH:-$HOME/Library/Caches/app.fourthdot.mac/swiftpm}
app="$dest/Drag2Quit.app"
if [[ -e "$app" ]]; then
    [[ -d "$app" && ! -L "$app" && $(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist") == app.fourthdot.mac ]] || exit 1
    if pgrep -x Drag2Quit >/dev/null; then
        echo "Quit Drag2Quit before updating the local app." >&2
        exit 1
    fi
fi
case "$mode" in
    dev|local|free)
        if [[ $mode == free ]]; then SIGN_IDENTITY=-; fi
        identity=${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | awk '/"Apple Development:/ && !found {print $2; found=1}')}
        identity=${identity:--}
        stamp=--timestamp=none ;;
    distribution)
        identity=${DEVELOPER_ID:?Missing Developer ID Application certificate}
        stamp=--timestamp ;;
    *) echo "Usage: ./scripts/build.sh [dev|local|free|distribution] [directory]" >&2; exit 2 ;;
esac
sdk=$(xcrun --sdk macosx --show-sdk-version)
flags=(-c release --scratch-path "$scratch" -Xlinker -platform_version -Xlinker macos -Xlinker 14.0 -Xlinker "$sdk")
flags+=(-Xlinker -rpath -Xlinker @executable_path/../Frameworks)
if [[ $mode != dev ]]; then flags+=(--arch arm64 --arch x86_64); fi
swift build "${flags[@]}"
products=$(swift build "${flags[@]}" --show-bin-path)
mkdir -p "$dest"
tmp=$(mktemp -d "$dest/.drag2quit.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
bundle="$tmp/Drag2Quit.app"
contents="$bundle/Contents"
mkdir -p "$contents"/{MacOS,Resources}
cp Packaging/Info.plist "$contents/"
iconset="$tmp/Drag2Quit.iconset"
mkdir "$iconset"
sips -s format png Packaging/Drag2Quit.svg --out "$tmp/icon.png" >/dev/null
for size in 16 32 128 256 512; do
    sips -Z "$size" "$tmp/icon.png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
    sips -Z "$((size * 2))" "$tmp/icon.png" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$iconset" -o "$contents/Resources/Drag2Quit.icns"
cp "$products/Drag2Quit" "$contents/MacOS/"
ditto --noextattr "$products/Drag2Quit_Drag2Quit.bundle" "$contents/Resources/Drag2Quit_Drag2Quit.bundle"
framework="$contents/Frameworks/Sparkle.framework"
ditto --noextattr "$products/Sparkle.framework" "$framework"
sparkle=("$scratch"/artifacts/*/Sparkle/LICENSE(N))
(( ${#sparkle} == 1 )) || { echo "Missing or ambiguous Sparkle license" >&2; exit 1; }
cp "$sparkle[1]" "$contents/Resources/Sparkle-LICENSE.txt"
# Ad hoc builds have no team identifier for hardened runtime library validation.
sign=(--force "$stamp" --sign "$identity")
if [[ "$identity" != - ]]; then sign+=(--options runtime); fi
versionDir="$framework/Versions/Current"
for component in "$versionDir"/XPCServices/*.xpc "$versionDir"/{Autoupdate,Updater.app} "$framework" "$bundle"; do
    codesign "${sign[@]}" "$component"
done
codesign --verify --deep --strict --all-architectures "$bundle"
codesign --verify --strict --all-architectures "$bundle"
if [[ "$mode" == distribution ]]; then
    details=$(codesign -dv --verbose=4 "$bundle" 2>&1)
    [[ $details == *"Authority=Developer ID Application:"* && $details == *"Timestamp="* && $details == *"(runtime)"* ]] || {
        echo "Developer ID, timestamp or Hardened Runtime verification failed." >&2; exit 1
    }
fi
if [[ -e "$app" ]]; then mv "$app" "$tmp/previous.app"; fi
if ! mv "$bundle" "$app"; then
    if [[ -e "$tmp/previous.app" ]]; then mv "$tmp/previous.app" "$app"; fi
    exit 1
fi
echo "$app"
