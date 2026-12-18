# Releasing Drag2Quit

Run the commands below from the repository root on a Mac with full Xcode installed. The scripts read the version and build number from `Packaging/Info.plist`. Keep the bundle identifier `app.fourthdot.mac` to preserve existing preferences. After a signing identity change, macOS may ask for Accessibility access again.

## Free releases with Sparkle

Version 0.2 is the first build with the updater. Users on 0.1 need to install it manually. Drag the extracted app to Applications before checking for updates. The free build uses ad hoc signing without Apple notarization. Gatekeeper may block the first launch, and macOS may require Accessibility approval again after an update.

1. Increment both `CFBundleShortVersionString` and the integer `CFBundleVersion` in `Packaging/Info.plist`. Sparkle compares the build number.
2. Run `./scripts/update.sh`. It tests the code, checks the public key, builds a universal app, and signs and verifies the update ZIP and feed. The script never uploads files. It refuses to overwrite an existing version directory.
3. Create a stable GitHub Release tagged `v<version>` in `h4ji/Drag2Quit`. Attach both files from `Release/v<version>/` before publishing it as Latest. Keep their names and contents unchanged. For 0.2 these are `Drag2Quit-0.2.zip` and `appcast.xml`.
4. Verify that [the latest feed](https://github.com/h4ji/Drag2Quit/releases/latest/download/appcast.xml) and its ZIP URL are downloadable without authentication. A private repo cannot serve this feed anonymously. Test from a previous updater-enabled build on a separate Mac.

The Sparkle Ed25519 signing key stays in the macOS login keychain under account `app.fourthdot.mac`. Keep an encrypted backup following the [Sparkle signing guide](https://sparkle-project.org/documentation/). Never commit a private key or replace the key for an existing release line. Forks must configure their own feed and public key before distribution.

The menu bar process checks for updates every two weeks by default. Settings can change the interval to 1, 7, 14 or 30 days, disable checks or opt into automatic installation. The settings subprocess never starts another updater.

## Optional Developer ID signing and notarization

1. In Xcode, select your Apple Developer Program team under **Settings > Accounts**. Use **Manage Certificates** to create a **Developer ID Application** certificate or import the team's certificate and private key.
2. Run `security find-identity -v -p codesigning` to check the available identities. If more than one matches, set `DEVELOPER_ID` to the SHA-1 fingerprint of the certificate you want to use.
3. Store your Apple account, Team ID and app-specific password in Keychain using the interactive command below. Keep credentials out of the repository and chat. To use an existing profile under another name, set `NOTARY_PROFILE` to its name.

```sh
xcrun notarytool store-credentials Drag2Quit
./scripts/release.sh --check
```

The preflight check queries notarization history to validate credentials. It does not submit the app. Distribution builds require a valid certificate, private key and notarization credentials.

## Build and verify

For a local test, run `./scripts/release.sh --local`. It creates a development-signed or ad hoc DMG in `Release/` with the suffix `-local.dmg`. This build skips notarization. Use it only for local testing.

For distribution, run `./scripts/release.sh --release`. Archive any existing release for the same version first, or update the version number. The script performs the following steps.

1. Run the tests and build a universal app for Apple silicon and Intel.
2. Sign the app with Developer ID, the hardened runtime and a secure timestamp.
3. Submit a ZIP of the app to Apple. After acceptance, staple and validate the ticket, then create and sign the DMG.
4. Submit the signed DMG and repeat ticket validation. The script saves notarization records in `Release/Notary/`.
5. Mount the DMG read-only, verify the app signature, version and Applications link, and check Gatekeeper. Write the DMG and SHA-256 checksum to `Release/`.

Verify the checksum for the version you built. For version 0.1, run the following command.

```sh
(cd Release && shasum -a 256 -c Drag2Quit-0.1.dmg.sha256)
```

On a second Mac, test downloading the DMG, copying the app to Applications, launching it and granting Accessibility access.

See Apple's [Developer ID](https://developer.apple.com/macos/distribution/) and [notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution/) guides.

## Publish a notarized DMG

1. Check the version and build number in `Packaging/Info.plist`. Match the tag to the release version, for example `v0.1`.
2. Review `git diff --cached --stat` and `git ls-files` before committing. Before making an existing repository public, also check earlier commits for personal data, credentials and build artifacts. Ignore rules apply only to untracked files.
3. Build the distribution DMG from the intended release commit and complete the checks above.
4. Include the changes, minimum macOS version and Accessibility setup instructions. Attach the distribution DMG and its matching `.dmg.sha256` file. Before marking it Latest, generate a signed Sparkle feed for the notarized DMG with the same key and version-specific download prefix used in `scripts/update.sh`. Attach that feed as `appcast.xml`. Keep local test builds, signing material and notarization logs private.

The scripts do not publish the release automatically.
