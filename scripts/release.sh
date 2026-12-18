#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
die() { print -u2 -- "$*"; exit 1; }

mode=${1:---release}
case "$mode" in
    --check|--local|--release) ;;
    *) die "Usage: ./scripts/release.sh [--check|--local|--release]" ;;
esac
profile=${NOTARY_PROFILE:-Drag2Quit}
version=$(plutil -extract CFBundleShortVersionString raw Packaging/Info.plist)
build=$(plutil -extract CFBundleVersion raw Packaging/Info.plist)
name="Drag2Quit-$version"
out="$PWD/Release"
export BUILD_SCRATCH=${BUILD_SCRATCH:-$HOME/Library/Caches/app.fourthdot.mac/swiftpm}
if [[ "$mode" == --local ]]; then
    name="$name-local"
    signing=local
else
    signing=distribution
    # Pin the actual certificate fingerprint, even when multiple teams are present.
    identities=$(security find-identity -v -p codesigning | awk '/"Developer ID Application:/ {print $2}')
    [[ -n "$identities" ]] || die "No valid Developer ID Application certificate and private key found. See docs/RELEASE.md."
    if [[ -z ${DEVELOPER_ID:-} ]]; then
        [[ "$identities" != *$'\n'* ]] || die "Multiple certificates found. Set DEVELOPER_ID to the SHA-1 fingerprint of the certificate to use."
        DEVELOPER_ID=$identities
    fi
    print -r -- "$identities" | grep -Fxq -- "$DEVELOPER_ID" || die "DEVELOPER_ID must match the SHA-1 fingerprint of a valid Developer ID Application certificate."
    export DEVELOPER_ID
    xcrun notarytool history --keychain-profile "$profile" --output-format json >/dev/null
    echo "Developer ID and notary credentials available."
    if [[ $mode == --check ]]; then exit 0; fi
fi
mkdir -p "$out"
if [[ "$mode" == --release && -e "$out/$name.dmg" ]]; then die "A release already exists. Archive it or change the version first."; fi
work=$(mktemp -d "$out/.pack.XXXXXXXX")
mount="$work/mounted"
root="$work/image"
app="$root/Drag2Quit.app"
dmg="$work/$name.dmg"
mounted=0
if diskutil image create from --help >/dev/null 2>&1; then
    create=(diskutil image create from --volumeName "Drag2Quit $version" --format UDZO "$root" "$dmg")
    attach=(diskutil image attach --nobrowse --readOnly --mountPoint "$mount" "$dmg")
    detach=(diskutil eject "$mount")
else
    create=(hdiutil create -volname "Drag2Quit $version" -srcfolder "$root" -fs HFS+ -format UDZO "$dmg")
    attach=(hdiutil attach "$dmg" -nobrowse -readonly -mountpoint "$mount")
    detach=(hdiutil detach "$mount")
fi
cleanup() {
    if (( mounted )); then
        "${detach[@]}" >/dev/null || return 1
    fi
    rm -rf "$work"
}
trap cleanup EXIT
notarize() {
    local archive=$1 target=$2 label=$3 result id verdict
    result="$out/Notary/$version-$build-$label-$(date +%Y%m%d-%H%M%S).json"
    mkdir -p "$out/Notary"
    xcrun notarytool submit "$archive" --keychain-profile "$profile" --wait --no-progress --output-format json >"$result" || {
        echo "Notarization command failed. Check $result for details." >&2
    }
    id=$(plutil -extract id raw "$result") || die "Missing notarization submission ID."
    verdict=$(plutil -extract status raw "$result") || die "Missing notarization status."
    if [[ "$verdict" != Accepted ]]; then
        xcrun notarytool log "$id" --keychain-profile "$profile" "${result%.json}-log.json" || true
        die "Apple notarization returned $verdict for submission $id."
    fi
    xcrun stapler staple "$target"
    xcrun stapler validate "$target"
}

swift test --scratch-path "$BUILD_SCRATCH"
./scripts/build.sh "$signing" "$root"
archs=$(lipo -archs "$app/Contents/MacOS/Drag2Quit")
[[ " $archs " == *" arm64 "* && " $archs " == *" x86_64 "* ]] || die "Expected universal binary, got $archs"
if [[ $mode == --release ]]; then
    ditto -c -k --keepParent "$app" "$work/app.zip"
    notarize "$work/app.zip" "$app" app
    spctl --assess --type execute --verbose=4 "$app"
fi
ln -s /Applications "$root/Applications"
"${create[@]}"
if [[ $mode == --release ]]; then
    codesign --sign "$DEVELOPER_ID" --timestamp --identifier app.fourthdot.mac.dmg "$dmg"
    notarize "$dmg" "$dmg" dmg
    codesign --verify --strict "$dmg"
    spctl --assess --type open --context context:primary-signature --verbose=4 "$dmg"
fi
hdiutil verify "$dmg"
mkdir "$mount"
"${attach[@]}"
mounted=1
[[ $(readlink "$mount/Applications") == /Applications ]]
installed="$mount/Drag2Quit.app"
codesign --verify --strict --all-architectures "$installed"
[[ $(plutil -extract CFBundleShortVersionString raw "$installed/Contents/Info.plist") == "$version" ]]
if [[ $mode == --release ]]; then
    xcrun stapler validate "$installed"
    spctl --assess --type execute --verbose=4 "$installed"
fi
"${detach[@]}"
mounted=0
(cd "$work"; shasum -a 256 "$name.dmg" >"$name.dmg.sha256")
mv "$dmg" "$work/$name.dmg.sha256" "$out/"
echo "$out/$name.dmg"
