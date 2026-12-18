#!/bin/zsh
# Build the ad hoc ZIP and signed appcast for a GitHub Release. Never upload here.
set -euo pipefail
cd "${0:A:h:h}"
export BUILD_SCRATCH=${BUILD_SCRATCH:-$HOME/Library/Caches/app.fourthdot.mac/swiftpm}
plist=Packaging/Info.plist
version=$(plutil -extract CFBundleShortVersionString raw "$plist")
account=$(plutil -extract CFBundleIdentifier raw "$plist")
feed=$(plutil -extract SUFeedURL raw "$plist")
repo=${feed%/releases/latest/download/appcast.xml}
[[ $repo == https://github.com/* && $repo != "$feed" ]] || exit 1
out="$PWD/Release/v$version"
if [[ -e $out ]]; then echo "Archive $out or increment the version first." >&2; exit 1; fi
mkdir -p Release
work=$(mktemp -d "$PWD/Release/.update.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
swift test --scratch-path "$BUILD_SCRATCH"
tools=("$BUILD_SCRATCH"/artifacts/*/Sparkle/bin(N))
(( ${#tools} == 1 )) || { echo "Expected one Sparkle tools directory" >&2; exit 1; }
bin=$tools[1]
publicKey=$("$bin/generate_keys" --account "$account" -p)
[[ "$publicKey" == "$(plutil -extract SUPublicEDKey raw "$plist")" ]] || {
    echo "Signing key does not match the embedded public key." >&2; exit 1
}
./scripts/build.sh free "$work"
app="$work/Drag2Quit.app"
archs=$(lipo -archs "$app/Contents/MacOS/Drag2Quit")
[[ " $archs " == *" arm64 "* && " $archs " == *" x86_64 "* ]] || exit 1
stage="$work/assets"
mkdir "$stage"
zip="Drag2Quit-$version.zip"
ditto -c -k --keepParent --sequesterRsrc "$app" "$stage/$zip"
prefix="$repo/releases/download/v$version/"
"$bin/generate_appcast" --account "$account" --maximum-deltas 0 --download-url-prefix "$prefix" "$stage"
xml="$stage/appcast.xml"
"$bin/sign_update" --account "$account" --verify "$xml"
value() { xmllint --xpath "string(//*[local-name()='$1'])" "$xml"; }
[[ $(value version) == "$(plutil -extract CFBundleVersion raw "$plist")" ]]
[[ $(xmllint --xpath 'string(//enclosure/@url)' "$xml") == "$prefix$zip" ]]
signature=$(xmllint --xpath 'string(//enclosure/@*[local-name()="edSignature"])' "$xml")
"$bin/sign_update" --account "$account" --verify "$stage/$zip" "$signature"
mv "$stage" "$out"
echo "Verified $out. Attach $zip and appcast.xml to the public release v$version."
