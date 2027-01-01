<p align="center">
  <img src="assets/oddkit-logo.png" width="160" alt="OddKit">
</p>

<h1 align="center">OddKit</h1>

<p align="center">
  <strong>Little tools for everyday development.</strong>
</p>

<p align="center">
  Native. Offline-first. Built with Blood.
</p>

<p align="center">
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/version-0.2.0-bc394b" alt="Version 0.2.0"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-555" alt="MIT license"></a>
  <a href="https://github.com/anomalyco/blood"><img src="https://img.shields.io/badge/Blood-0.0.30-555" alt="Blood 0.0.30"></a>
  <img src="https://img.shields.io/badge/macOS-15%2B%20Apple%20Silicon-555" alt="macOS 15 or newer on Apple Silicon">
</p>

![The JSON Formatter in the dark theme](docs/screenshot-dark.png)

OddKit puts the small jobs of a developer's day in one window: format some JSON, read a token, compare two snippets, turn a timestamp into a date. Nothing you paste leaves your computer.

- **Native.** A real desktop app written in [Blood](https://github.com/anomalyco/blood) and drawn on the GPU, with no web view inside.
- **Private and offline.** No accounts, no telemetry and no network requests. What you type is never saved.
- **Small.** Ten independent tools that update as you type, built only on Blood's own packages.

## Tools

**Data**

| Tool | What it does |
|---|---|
| JSON Formatter | Formats, minifies and validates, with the line and column of any error |
| JWT Decoder | Shows a token's header, payload, dates and whether it has expired. It does not verify signatures |

**Encoding & Conversion**

| Tool | What it does |
|---|---|
| Base64 | Encodes and decodes UTF-8 text |
| Unix Timestamp | Converts seconds or milliseconds to UTC and local dates, and back |
| URL Encoder | Percent-encodes and decodes, in component or form style |
| Number Base | Converts between binary, octal, decimal and hexadecimal, from −2⁶³ to 2⁶⁴−1 |

**Generators**

| Tool | What it does |
|---|---|
| UUID Generator | Makes up to 100 random version 4 UUIDs at a time |

**Text**

| Tool | What it does |
|---|---|
| Case Converter | Switches between camelCase, snake_case, Title Case and five more |
| Text Diff | Compares two texts side by side, optionally ignoring whitespace or case |
| Regex Tester | Lists matches and capture groups, and stays responsive on any pattern |

Press <kbd>⌘F</kbd> to search the tools and <kbd>Return</kbd> to open the first match. Each tool keeps its contents while you use another.

![Text Diff in the light theme](docs/screenshot-light.png)

## Getting started

Download the app from the [v0.2.0 release](https://github.com/sangnt1552314/OddKit/releases/tag/v0.2.0), unzip it and drag `OddKit.app` into Applications. It needs macOS 15 or newer on Apple Silicon.

The app is not notarized by Apple, so macOS blocks it the first time. Open it once, then go to System Settings > Privacy & Security and choose Open Anyway.

### Build from source

You need:

- macOS 15 or newer on Apple Silicon
- Xcode Command Line Tools 16.3 or newer: `xcode-select --install`
- Blood 0.0.30:

  ```sh
  curl -fsSL https://blood-lang.org/install.sh | sh
  export PATH="$HOME/.blood/bin:$PATH"
  ```

Then:

```sh
git clone https://github.com/sangnt1552314/OddKit.git
cd OddKit
blood run
```

To get a Mac app, run `./scripts/bundle-macos.sh` and drag `dist/OddKit.app` into Applications.

The first build downloads Blood's packages, and later builds work offline. Linux and Windows are untested.

## Architecture

```text
 Application Shell     window, sidebar, status bar
         ↓
   Tool Registry       the list of tools, and where messages go
         ↓
 Independent Tools     logic, state, view and tests for each
         ↓
 Shared Utilities      text panels, buttons, theme, clipboard
```

Adding a tool means one new folder in `tools/` and a few lines in the registry; the compiler points out any you miss. [docs/architecture.md](docs/architecture.md) has the steps and the details.

## Roadmap

Ideas, none of them started:

- **Data:** JSON tree viewer, YAML converter, XML formatter, CSV viewer, SQL formatter, Markdown preview
- **Encoding & Conversion:** colors, byte sizes, HTML entities, Unicode inspector
- **Generators:** mock data, lorem ipsum, QR codes, hashes
- **Text:** text cleaner, string inspector, escape and unescape, slugs
- **System:** ports, environment variables, `.env` diff, file metadata, HTTP status reference, cURL builder, cron explainer

## Contributing

Bug reports, ideas and new tools are all welcome. For anything large, please open an [issue](https://github.com/sangnt1552314/OddKit/issues) first so we can talk it through. Before sending a pull request, run:

```sh
blood check
blood test
blood lint
```

## License

[MIT](LICENSE)
