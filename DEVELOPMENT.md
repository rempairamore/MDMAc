# Developing MDMAc

How to build MDMAc, release a new version and find your way around the code. To install and use the app, see the [README](README.md).

## Build it yourself

You need macOS 13 or later and Xcode 15 or later.

```sh
git clone https://github.com/rempairamore/MDMAc.git
cd MDMAc
scripts/build.sh
```

`scripts/build.sh` builds `build/MDMAc.app`, a Universal binary (`arm64` + `x86_64`) with the Quick Look extension, signs it ad hoc and packs it into `build/MDMAc_v<version>.dmg`. It also prints the `version` and `sha256` for the Homebrew cask.

| Variable | Default | Meaning |
| --- | --- | --- |
| `VERSION` | the `VERSION` file | `CFBundleShortVersionString` and DMG name |
| `BUILD` | same as `VERSION` | `CFBundleVersion` |
| `SIGN_ID` | `-` (ad hoc) | Signing identity, for example `"Developer ID Application: Your Name (TEAMID)"` |

<details>
<summary><strong>Signing and notarizing with a Developer ID</strong></summary>

```sh
SIGN_ID="Developer ID Application: Your Name (TEAMID)" scripts/build.sh
xcrun notarytool submit build/MDMAc_v<version>.dmg --keychain-profile <profile> --wait
xcrun stapler staple build/MDMAc_v<version>.dmg
```

</details>

## Release a new version

1. Raise the number in `VERSION` (for example `1.0.1`) and add a `## v1.0.1` section to `CHANGELOG.md`.
2. Merge to `main`.

The [release workflow](.github/workflows/release.yml) builds the Universal DMG on GitHub's Macs, attests its build provenance, scans it with [VirusTotal](https://www.virustotal.com) and publishes the release, with the changelog section as notes. Then it opens and merges a pull request in [rempairamore/homebrew-tap](https://github.com/rempairamore/homebrew-tap) that updates `version` and `sha256` in `Casks/mdmac.rb`, once `brew style` and `brew audit --cask --strict --online` pass.

Pull requests only build the DMG and attach it to the run. A tag like `v1.0.1-rc.1` publishes a prerelease and leaves Homebrew alone.

| Repository secret | Used for |
| --- | --- |
| `HOMEBREW_TAP_TOKEN` | Updating the tap: a fine-grained token with read and write access to **Contents** and **Pull requests** of `rempairamore/homebrew-tap` |
| `VIRUSTOTAL_API_KEY` | The VirusTotal scan, skipped without it |

## Where things are

```
Sources/MDMAc/            The app
  MDMAcApp.swift          App entry, Markdown types, theme
  DocumentView.swift      Window: table of contents, preview, find bar, zoom and editor buttons
  Welcome.swift           Welcome window and recent files
  DocumentModel.swift     Web view, rendering, link handling
  FileWatcher.swift       Reload on save (also when editors replace the file)
  Editors.swift           Editor buttons: storage and "Open in…"
  SettingsView.swift      Settings window
Sources/MDMAcQuickLook/   The Quick Look extension: a file to a self-contained HTML page
Resources/                Info.plist files, sandbox entitlements, icon, web/ (page, stylesheet, renderer)
  web/code.js             Which view a file name gets, and the code view (YAML, TOML, dotenv, Dockerfile, ignore files); shared by the app and Quick Look
tests/code.test.js        Checks for code.js: node tests/code.test.js
scripts/build.sh          Universal build, signing, DMG
scripts/make-icon.swift   Draws the app icon
.github/workflows/        Release and Homebrew tap update
VERSION, CHANGELOG.md     Version of the next release and its notes
```

To redraw the icon:

```sh
swift scripts/make-icon.swift /tmp/AppIcon.iconset && iconutil -c icns /tmp/AppIcon.iconset -o Resources/AppIcon.icns
```

## File types on macOS

The names and extensions MDMAc opens are listed under **Supported file types** in the [README](README.md#good-to-know). How macOS sees them:

macOS knows the standard Markdown type (`net.daringfireball.markdown`) only for `.md`, `.markdown` and `.mdown`. MDMAc declares its own type, `app.mdmac.markdown`, for the other spellings. The app and Quick Look also accept the Markdown types other apps declare: `public.markdown`, `net.ia.markdown` (iA Writer), `com.unknown.md` and `org.quarto.qmarkdown` (Quarto).

YAML has a system type, `public.yaml`. TOML has one (`public.toml`) only where an app declares it, so MDMAc declares it too. `Dockerfile` and `.env` have none (`public.data`), and their variants get a dynamic type from their extension: Quick Look matches those types exactly, so `Resources/QuickLook/Info.plist` lists them one by one.
