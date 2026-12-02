# Changelog

## v1.0.1

- Quick Look now shows local images written as HTML, such as `<img src="docs/icon.png">` and `<picture>` light/dark images, common in GitHub READMEs. Before, only Markdown images (`![](…)`) appeared.

## v1.0.0

- Native Markdown viewer: rendered preview, table of contents sidebar that follows the scroll position, live reload when the file changes, light/dark theme
- Up to 3 "Open in…" buttons for your editors (VS Code, TextEdit, CotEditor by default), configurable in Settings
- Quick Look extension: press the space bar on a Markdown file in Finder
- Opens `.md`, `.markdown`, `.mdown` and the less common spellings (`.mkd`, `.mkdn`, `.mdwn`, `.rmd`, `.qmd`, …)
- Scripts inside documents never run
- Universal binary (Apple Silicon + Intel), macOS 13 Ventura or later
