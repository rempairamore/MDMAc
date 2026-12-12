# Changelog

## v1.3.0

- Find in the document: click **Find** in the toolbar or press ⌘F. Every match is highlighted and counted ("3 of 12"). Return or ⌘G goes to the next match, ⇧⌘G to the previous one, and Esc closes the bar. It works in Markdown and in the code views, and keeps up when the file changes.

## v1.2.1

- Editor buttons only show editors that are installed, and the first one is VS Code or, without it, VSCodium. Before, a VS Code button appeared on every Mac.
- An editor you picked and later removed from your Mac stays in Settings, marked *Not installed*, so you can take it off the list. **Restore defaults** follows what is installed.

## v1.2.0

- New files: YAML (`.yaml`, `.yml`), TOML (`pyproject.toml`, `uv.lock`, `Cargo.lock`…), `.env` files (`.env`, `.env.example`, `.env.local`, `prod.env`…), Dockerfiles (`Dockerfile`, `Dockerfile.dev`, `Containerfile`…) and ignore files (`.gitignore`, `.dockerignore`…) open with syntax highlighting and line numbers, in the app and in Quick Look. The sidebar lists the YAML keys, the TOML tables, the variables, the build stages or the sections.
- More Markdown: MDX (`.mdx`, without its `import` and `export` lines), `.mdc`, rules for AI assistants (`.cursorrules`, `.windsurfrules`, `.clinerules`) and project documents without an extension (`CHANGELOG`, `CONTRIBUTING`, `TODO`…), in the app and in Quick Look.
- Dracula theme: pick it in Settings, next to light and dark. It colors the document, the sidebar and the Quick Look preview.
- MDMAc is offered under **Open With** for YAML, TOML, `.env`, Dockerfile and ignore files, without becoming their default app.
- The Open panel no longer greys out files that aren't Markdown, because `Dockerfile` and `.env` have no file type macOS could filter on. A file that isn't text is refused with a clear message.

## v1.1.0

- Welcome window: MDMAc no longer starts on the Finder open panel. It shows your recent files (grouped by Today, Previous 7 days and Earlier) and a big **Open .md file** button. Drop a file on the window to open it, and reopen it any time with **Window → Welcome to MDMAc** (⇧⌘1).
- Zoom: ⌘+ and ⌘- (or the magnifying glass buttons next to the editor buttons) change the text size; ⌘0 goes back to 100%. The size applies to every window and is kept between launches.

## v1.0.1

- Quick Look now shows local images written as HTML, such as `<img src="docs/icon.png">` and `<picture>` light/dark images, common in GitHub READMEs. Before, only Markdown images (`![](…)`) appeared.

## v1.0.0

- Native Markdown viewer: rendered preview, table of contents sidebar that follows the scroll position, live reload when the file changes, light/dark theme
- Up to 3 "Open in…" buttons for your editors (VS Code, TextEdit, CotEditor by default), configurable in Settings
- Quick Look extension: press the space bar on a Markdown file in Finder
- Opens `.md`, `.markdown`, `.mdown` and the less common spellings (`.mkd`, `.mkdn`, `.mdwn`, `.rmd`, `.qmd`, …)
- Scripts inside documents never run
- Universal binary (Apple Silicon + Intel), macOS 13 Ventura or later
