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

MDMAc is a lightweight Markdown viewer for macOS that makes reading and navigating Markdown files effortless. Enjoy live previews and instant Quick Look support directly in Finder.

## Features

- **Quick Look in Finder.** Press the space bar on a Markdown file and read it fully rendered. No app to open.
- **Live preview next to your editor.** One click opens the file in VS Code, VSCodium, CotEditor or any app you choose. Save, and the preview updates by itself.
- **GitHub-style rendering.** Tables, task lists, code blocks and images look the way they do on GitHub, with a table of contents for long documents.
- **Not only Markdown.** YAML, TOML, `.env` and Dockerfiles open with syntax highlighting, in the app and in Quick Look.
- **Native and tiny.** A real Mac app under 1 MB, for Apple silicon and Intel. Works offline and never changes your files.

## Install

### Homebrew

Install:

```sh
brew install --cask rempairamore/tap/mdmac
```

Update:

```sh
brew upgrade --cask rempairamore/tap/mdmac
```

Uninstall (add `--zap` to remove its settings and caches too):

```sh
brew uninstall --cask rempairamore/tap/mdmac
```

> [!NOTE]
> MDMAc is not notarized by Apple, so macOS stops it the first time you open it. Open **System Settings → Privacy & Security**, click **Open Anyway**, and open MDMAc again. You only do this once per version.

### Manual install

- **Install:** download `MDMAc_v<version>.dmg` from the [latest release](https://github.com/rempairamore/MDMAc/releases/latest), open it and drag **MDMAc** into **Applications**. The same app runs on Apple silicon and Intel Macs.
- **Update:** download the new DMG and drag MDMAc into **Applications**, replacing the old one. Your settings are kept.
- **Uninstall:** drag MDMAc from **Applications** to the Trash.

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

</details>

<details>
<summary><strong>What MDMAc puts on your Mac</strong></summary>

- `/Applications/MDMAc.app`, with the Quick Look extension inside (`Contents/PlugIns/MDMAcQuickLook.appex`).
- Settings: `~/Library/Preferences/app.mdmac.MDMAc.plist`.
- Caches of the preview: `~/Library/Caches/app.mdmac.MDMAc` and `~/Library/WebKit/app.mdmac.MDMAc`.
- The Quick Look extension's sandbox: `~/Library/Containers/app.mdmac.MDMAc.QuickLook`. The extension can read files, so it can show images next to a document and see which theme you picked in MDMAc, but cannot write them or reach the network.

`brew uninstall --zap` removes all of them.

</details>

## Development

To build MDMAc from source, release a version or find your way around the code, read [DEVELOPMENT.md](DEVELOPMENT.md).

## License

MDMAc is free software, released under the [GNU General Public License v3.0](LICENSE).

Markdown is parsed by [marked](https://github.com/markedjs/marked), bundled in `Resources/web/marked.js` so MDMAc works offline, under its own MIT license.
