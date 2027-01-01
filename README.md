# OddKit

**Little tools for everyday development.**

OddKit is a small native desktop app that puts everyday developer utilities in one window. It is written in [Blood](https://github.com/anomalyco/blood) and drawn on the GPU by Blood's own `ui` library, with no web view.

Everything runs on your computer. There are no accounts, telemetry or network requests, and the text you put into a tool is never saved.

![The JSON Formatter in the dark theme](docs/screenshot-dark.png)

![The Base64 tool in the light theme](docs/screenshot-light.png)

## Tools

| Tool | What it does |
|---|---|
| **JSON Formatter** | Formats with 2 spaces, 4 spaces or tabs, minifies, and validates. Errors give the line and column. Number spellings, escapes and key order stay as you wrote them. |
| **Base64** | Encodes UTF-8 text and decodes it back. Decoding ignores line breaks and spaces. |
| **Case Converter** | Converts between lowercase, UPPERCASE, camelCase, PascalCase, snake_case, kebab-case, CONSTANT_CASE and Title Case, one line at a time. |

Results update as you type, and each tool keeps its text while you use another.

- <kbd>⌘F</kbd> moves to the tool search, and <kbd>Return</kbd> opens the first match.
- The theme button in the status bar switches between Auto (follows macOS), Light and Dark.

## Requirements

- macOS 15 or newer on Apple Silicon
- Xcode Command Line Tools 16.3 or newer: `xcode-select --install`
- Blood 0.0.30, the version pinned in `package.blood`:

  ```sh
  curl -fsSL https://blood-lang.org/install.sh | sh
  export PATH="$HOME/.blood/bin:$PATH"
  ```

Linux and Windows are not tested yet. Blood's `ui` supports both, Windows experimentally.

## Build and run

```sh
blood run                # build and open the app
blood build -o oddkit    # build an optimized program
blood test               # run the tests
blood check              # check types and ownership
blood lint               # check style
```

The first build downloads Blood's `ui` packages. After that, building works offline.

## How it is organized

```text
main.blood              starts the app
core/
  app.blood             window, main loop, clipboard writes
  state.blood           app state and messages
  registry.blood        the list of tools, their categories and search
  caret.blood           keeps the caret in view in long text
shell/
  layout.blood          workspace and status bar
  sidebar.blood         search and tool list
shared/
  workbench.blood       the input/output workspace that standard tools use
  components.blood      buttons, captions and text panels
  text_pane.blood       a text area's document and undo history
  theme.blood           colors
  settings.blood        the saved theme choice
tools/
  json_formatter/       logic.blood, tool.blood, view.blood, logic_tests.blood
  base64/
  case_converter/
```

Each tool has its own `State`, `Msg`, `update` and `draw`. The registry wraps those in one enum, and the rest of the app only talks to the registry, so the core knows nothing about what a tool does. Logic files are plain functions from text to text, with no UI.

The only files OddKit touches are its own settings, in `~/Library/Application Support/OddKit/settings.json` on macOS. `package.blood` does not grant the `.Net` capability, so the compiler refuses OddKit code that uses Blood's network services.

## Add a tool

1. Create `tools/<your_tool>/` with the namespace `oddkit.tools.<your_tool>`.
2. Write the processing in `logic.blood` as plain functions, and test them in `logic_tests.blood`.
3. In `tool.blood`, define `INFO`, `State`, `State.new`, `Msg` and `update`.
4. In `view.blood`, define `draw(s: State, mut v: ui.View<Msg>, t: oddkit.shared.Theme)`.
5. Register it in `core/registry.blood`: add it to `Tool`, `TOOLS`, `ToolStates` and `ToolMsg`. The compiler then points to each `match` that needs a new line.

There are two kinds of tool:

- **Standard tools** turn one text into another. Keep an `oddkit.shared.Workbench` in your state, and it handles input, output, copy, clear and the status line. `tools/base64/` is the shortest example.
- **Custom tools** draw whatever they need in `draw`. They don't need a `Workbench`.

Run `blood check`, `blood test` and `blood lint` before you send a change.

## Known limits

- Blood is pre-alpha and changes between releases, so OddKit is pinned to one version. Read `blood guide upgrading` before you raise the pin.
- Blood's `ui` does not report the system theme. OddKit asks macOS with the `defaults` command when it starts and when its window gains focus.
- `core/caret.blood` and `core/app.blood` use a few parts of `ui` that are public but meant for internal use, because `ui` has no call to scroll to the caret yet. Check these first after an upgrade.
- The build produces a plain program, not a signed `.app` bundle.

## Roadmap

None of these are started.

- **Data:** JSON tree viewer, YAML converter, XML formatter, CSV viewer, SQL formatter, Markdown preview
- **Encoding and conversion:** URL encoder, Unix timestamps, number bases, colors, byte sizes, HTML entities, Unicode inspector
- **Text:** regex tester, text diff, text cleaner, string inspector, escape/unescape, slug generator, lorem ipsum
- **Generators and inspectors:** UUID, mock data, JWT decoder, QR codes, hashes, cron explainer
- **System:** ports, environment variables, `.env` diff, file metadata, HTTP status reference, cURL builder

## License

[MIT](LICENSE)
