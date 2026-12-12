<p align="center">
  <img src="docs/mdmac-icon.png" width="112" height="112" alt="MDMAc app icon: a two-tone capsule with the Markdown mark and the Mac command key">
</p>

<h1 align="center">MDMAc</h1>

<p align="center"><strong>A lightweight, native Markdown viewer for macOS.</strong></p>

<p align="center">
  <a href="https://github.com/rempairamore/MDMAc/releases/latest"><img src="https://img.shields.io/github/v/release/rempairamore/MDMAc?color=534ab7&label=release" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B-24292f" alt="Requires macOS 13 or later">
  <img src="https://img.shields.io/badge/Universal-Apple%20silicon%20%7C%20Intel-24292f" alt="Universal binary for Apple silicon and Intel">
  <img src="https://img.shields.io/badge/brew-rempairamore%2Ftap%2Fmdmac-ef9f27" alt="Install with Homebrew: rempairamore/tap/mdmac">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-e76f42" alt="License: GPL-3.0"></a>
</p>

<p align="center">
  <img src="docs/window.png" width="780" alt="MDMAc in the Dracula theme showing its own README: a table of contents on the left, the Homebrew install command and a table of Homebrew commands on the right, and the Find, zoom and editor buttons at the top">
</p>

<p align="center"><sub>The screenshots show the Dracula theme. Unless you pick a theme, MDMAc follows the light or dark look of macOS.</sub></p>

MDMAc opens your Markdown files in a clean, rendered preview. A table of contents on the left takes you to any section, and the buttons at the top open the same file in your editor with one click. Press the space bar on a Markdown file in Finder and you get the same preview in Quick Look, without opening the app. YAML, TOML, `.env`, Dockerfile and `.gitignore` files open too, with syntax highlighting.

## Features

- **Read, don't edit.** Headings, tables, task lists, code blocks, images and links, rendered the way GitHub renders them. MDMAc never changes your files.
- **Find your way.** The sidebar lists every heading and highlights the one you are reading. Click a heading to jump to it.
- **Find a word.** Press ⌘F: every match is highlighted and counted, and Return takes you to the next one.
- **Open in your editor.** Up to three buttons, one per editor. At first they are the ones you have among VS Code (or VSCodium), TextEdit and CotEditor; after, any app from your Applications folder.
- **Always up to date.** Save the file in your editor and the preview refreshes, keeping your place on the page.
- **Your size.** Zoom in and out with ⌘+ and ⌘-, or with the buttons at the top. MDMAc remembers it.
- **Pick up where you left off.** The welcome window lists the files you opened recently.
- **Quick Look.** Select a Markdown file in Finder and press the space bar for an instant preview.
- **Every spelling of Markdown.** `.md`, `.markdown`, `.mkd`, `.mdown`, R Markdown (`.rmd`), Quarto (`.qmd`), MDX (`.mdx`), rules for AI assistants (`.mdc`, `.cursorrules`) and more. A `CHANGELOG` or `TODO` without an extension opens too.
- **Config files too.** YAML (`.yaml`, `.yml`), TOML (`pyproject.toml`, `uv.lock`), `.env` files, Dockerfiles and ignore files (`.gitignore`, `.dockerignore`) open with syntax highlighting and line numbers, in the app and in Quick Look. The sidebar lists the YAML keys, the TOML tables, the variables, the build stages or the sections.
- **Light, dark or Dracula.** Follows macOS, or pick a theme in Settings. [Dracula](https://draculatheme.com) colors the document, the sidebar and the Quick Look preview.
- **Small and private.** A native app, under 1 MB to download, that works offline and never runs scripts hidden in a document.

## Install

### Homebrew

```sh
brew install --cask rempairamore/tap/mdmac
```

### Download

1. From the [latest release](https://github.com/rempairamore/MDMAc/releases/latest), download `MDMAc_v<version>.dmg`. The same app runs on Apple silicon and Intel Macs.
2. Open it and drag **MDMAc** into **Applications**.

> [!NOTE]
> MDMAc is not notarized by Apple, so macOS stops it the first time you open it. Open **System Settings → Privacy & Security**, click **Open Anyway**, and open MDMAc again. You only do this once per version.

### Make it your Markdown app

MDMAc opens the less common spellings (`.mkd`, `.rmd`, `.qmd`…) on its own. For `.md` and `.markdown`, open **MDMAc → Settings** (⌘,) and click **Make MDMAc the default**. In Finder you can also select a `.md` file, choose **File → Get Info**, pick MDMAc under **Open with** and click **Change All…**.

YAML, TOML, `.env`, Dockerfile and ignore files keep opening in your editor: MDMAc never makes itself their default. You find it under **Open With**, and the space bar preview works right away.

## Quick start

- **Open a file:** double-click it in Finder, or drag it onto the MDMAc icon. When MDMAc starts on its own, the welcome window lists your recent files: click one, drop a file on the window, or click **Open .md file** (⌘O). **Window → Welcome to MDMAc** (⇧⌘1) brings it back.
- **Jump to a section:** click a heading in the sidebar. The sidebar button at the top left hides it and gives the document the whole window.
- **Search:** click **Find** or press ⌘F and type. Return or ⌘G goes to the next match, ⇧⌘G to the previous one, Esc closes the bar.
- **Edit it:** click your editor's button at the top. Save, and the preview follows.
- **Change the text size:** ⌘+ and ⌘-, or the magnifying glasses next to the editor buttons. ⌘0 goes back to 100%. The size applies to every window.
- **Peek without opening:** select a Markdown file in Finder and press the space bar. Quick Look turns on after you open MDMAc once.

<p align="center">
  <img src="docs/quicklook.gif" width="720" alt="Animation: in Finder, README.md is selected and the space bar pressed; Quick Look shows it rendered by MDMAc in the Dracula theme, images included. Then the same for compose.yaml and Dockerfile, shown as highlighted source">
</p>

## A quick tour

<p align="center">
  <img src="docs/find.png" width="780" alt="A compose.yaml file in MDMAc: highlighted YAML with line numbers, its keys in the sidebar, and the find bar on match 2 of 4 for the word image">
</p>

- **Config files** open as highlighted source with line numbers. The sidebar lists the YAML keys, the TOML tables, the variables, the build stages or the sections, and takes you to them.
- **Find** highlights every match and counts them. The arrows, Return and ⌘G move from one to the next.

<p align="center">
  <img src="docs/settings.png" width="480" alt="MDMAc Settings: three editor buttons (TextEdit, CotEditor, VSCodium) with arrows to reorder them, the theme set to Dracula, and the reload and default app options">
</p>

- **Editor buttons:** choose up to three editors with **Add editor…**, rename a button by clicking its label, and change the order with the arrows: the top one is the leftmost in the window. **Restore defaults** brings back VS Code (or VSCodium), TextEdit and CotEditor, those that are installed.
- **Theme:** automatic, light, dark or Dracula. Quick Look follows macOS for light and dark, and uses Dracula when you pick it here.
- **Reload when the file changes:** turn it off if you prefer the preview to stay as it was when you opened it.
- **Links** to other Markdown files open in MDMAc, links to websites open in your browser, and links to other files show them in Finder.

## Update

```sh
brew upgrade --cask rempairamore/tap/mdmac
```

If you downloaded the DMG, drag the new MDMAc into **Applications** and replace the old one. Your settings are kept.

## Uninstall

```sh
brew uninstall --cask rempairamore/tap/mdmac
```

Add `--zap` to also remove its settings and caches. Without Homebrew, drag MDMAc from **Applications** to the Trash.

## Troubleshooting

| What you see | What to do |
| --- | --- |
| *"MDMAc" can't be opened* | Open **System Settings → Privacy & Security** and click **Open Anyway**. |
| The space bar shows plain text or another app's preview | Open MDMAc once. If another app also previews Markdown (Glance, QLMarkdown…), turn off the one you don't want under **System Settings → General → Login Items & Extensions → Quick Look**. |
| Quick Look still shows the old version after an update | Run `qlmanage -r` in Terminal. |
| `.md` files still open in another app | **MDMAc → Settings → Make MDMAc the default**. |
| An editor button is missing | MDMAc only shows editors that are installed. In Settings, remove the one marked *Not installed* and choose another with **Add editor…**, or click **Restore defaults**. |
| An image is missing | MDMAc shows images stored next to the file and images from the web. In Quick Look, images from the web may not appear. |
| A `.env` file isn't in Finder or in the Open panel | Files whose name starts with a dot are hidden. Press ⇧⌘. (Shift, Command, period) to show them. |
| MDMAc isn't under **Open With** for `.env.example`, `Dockerfile.dev`, `uv.lock` or `.mdx` | macOS suggests no app for extensions it doesn't know. Choose **Open With → Other…**, or drop the file on the MDMAc welcome window. Quick Look works for these files. |

## Good to know

- MDMAc is a viewer: it reads files and never writes them.
- In an `.mdx` file the `import` and `export` lines are hidden, and components show their text only: MDMAc doesn't run them.
- Markdown can contain HTML. MDMAc shows it, but never runs scripts from a document, in the app or in Quick Look. Links to files that are not Markdown are shown in Finder, never launched.
- YAML front matter at the top of a file (between `---` lines) is hidden.
- `.env` files are shown as they are, secrets included, in the app and in Quick Look.
- `Dockerfile`, `.env` and `.gitignore` have no file type of their own on macOS, so MDMAc's Quick Look extension is also asked about other files without a type. It declines them, and Quick Look shows its standard preview.

<details>
<summary><strong>Supported file types</strong></summary>

**Markdown, rendered:** `.md`, `.markdown`, `.mdown`, `.mdwn`, `.mkd`, `.mkdn`, `.mkdown`, `.markdn`, `.mdtxt`, `.mdtext`, `.rmd` (R Markdown), `.qmd` (Quarto), `.livemd` (Livebook), `.mdx` and `.mdc`. Also, by name:

- Rules for AI assistants: `.cursorrules`, `.windsurfrules`, `.clinerules`
- Project documents without an extension: `CHANGELOG`, `CHANGES`, `HISTORY`, `CONTRIBUTING`, `CONTRIBUTORS`, `AUTHORS`, `MAINTAINERS`, `TODO`, `NOTICE`. They are often plain text, so their line breaks are kept. macOS previews some of these names itself (`AUTHORS`, like `README` and `LICENSE`): for those, Quick Look shows plain text.

**Shown as highlighted source:**

- YAML: `.yaml`, `.yml`
- TOML: `.toml`, `uv.lock`, `Cargo.lock`, `poetry.lock`, `pdm.lock`, `Pipfile`
- dotenv: `.env`, names that start with `.env.` (`.env.example`, `.env.local`, `.env.production`…) and names that end with `.env` (`prod.env`)
- Dockerfile: `Dockerfile`, `Containerfile`, names that start with `Dockerfile.` (`Dockerfile.dev`) and names that end with `.dockerfile`
- Ignore files: `.gitignore`, `.dockerignore` and other names that start with a dot and end with `ignore` (`.npmignore`, `.eslintignore`…)
- Copies of these that end with `.example`, `.sample` or `.dist`, such as `compose.yml.example`

The file name decides. In Quick Look, the variants are recognized when they end with `.example`, `.sample`, `.dist`, `.env`, `.local`, `.dev`, `.development`, `.prod`, `.production`, `.staging`, `.test` or `.dockerfile`; the app opens all of them. `.mdx`, `.mdc` and `.lock` are listed the same way.

macOS knows the standard Markdown type (`net.daringfireball.markdown`) only for `.md`, `.markdown` and `.mdown`. MDMAc declares its own type, `app.mdmac.markdown`, for the other spellings. The app and Quick Look also accept the Markdown types other apps declare: `public.markdown`, `net.ia.markdown` (iA Writer), `com.unknown.md` and `org.quarto.qmarkdown` (Quarto).

YAML has a system type, `public.yaml`. TOML has one (`public.toml`) only where an app declares it, so MDMAc declares it too. `Dockerfile` and `.env` have none (`public.data`), and their variants get a dynamic type from their extension: Quick Look matches those types exactly, so `Resources/QuickLook/Info.plist` lists them one by one.

</details>

<details>
<summary><strong>What MDMAc puts on your Mac</strong></summary>

- `/Applications/MDMAc.app`, with the Quick Look extension inside (`Contents/PlugIns/MDMAcQuickLook.appex`).
- Settings: `~/Library/Preferences/app.mdmac.MDMAc.plist`.
- Caches of the preview: `~/Library/Caches/app.mdmac.MDMAc` and `~/Library/WebKit/app.mdmac.MDMAc`.
- The Quick Look extension's sandbox: `~/Library/Containers/app.mdmac.MDMAc.QuickLook`. The extension can read files, so it can show images next to a document and see which theme you picked in MDMAc, but cannot write them or reach the network.

`brew uninstall --zap` removes all of them.

</details>

## For developers

### Build it yourself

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
xcrun notarytool submit build/MDMAc_v1.0.0.dmg --keychain-profile <profile> --wait
xcrun stapler staple build/MDMAc_v1.0.0.dmg
```

</details>

### Release a new version

1. Raise the number in `VERSION` (for example `1.0.1`) and add a `## v1.0.1` section to `CHANGELOG.md`.
2. Merge to `main`.

The [release workflow](.github/workflows/release.yml) builds the Universal DMG on GitHub's Macs, attests its build provenance, scans it with [VirusTotal](https://www.virustotal.com) and publishes the release, with the changelog section as notes. Then it opens and merges a pull request in [rempairamore/homebrew-tap](https://github.com/rempairamore/homebrew-tap) that updates `version` and `sha256` in `Casks/mdmac.rb`, once `brew style` and `brew audit --cask --strict --online` pass.

Pull requests only build the DMG and attach it to the run. A tag like `v1.0.1-rc.1` publishes a prerelease and leaves Homebrew alone.

| Repository secret | Used for |
| --- | --- |
| `HOMEBREW_TAP_TOKEN` | Updating the tap: a fine-grained token with read and write access to **Contents** and **Pull requests** of `rempairamore/homebrew-tap` |
| `VIRUSTOTAL_API_KEY` | The VirusTotal scan, skipped without it |

### Where things are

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

## License

MDMAc is free software, released under the [GNU General Public License v3.0](LICENSE).

Markdown is parsed by [marked](https://github.com/markedjs/marked), bundled in `Resources/web/marked.js` so MDMAc works offline, under its own MIT license.
