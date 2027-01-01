# Architecture

```text
main.blood              starts the app
core/
  app.blood             window, main loop, clipboard writes
  state.blood           app state and messages
  registry.blood        the list of tools, their categories and search
  caret.blood           keeps the caret in view in long text
shell/
  layout.blood          title bar, workspace and status bar
  sidebar.blood         search and tool list
shared/
  workbench.blood       the input/output workspace that standard tools use
  components.blood      buttons, fields, captions, value rows and text panels
  text_pane.blood       a text area's document and undo history
  copier.blood          copy buttons for tools with several values
  clipboard.blood       text waiting to be written to the clipboard
  dates.blood           dates as people read them
  theme.blood           colors
  settings.blood        the saved theme choice
  forward.blood         passes a nested update's commands to its parent
tools/<name>/
  logic.blood           plain functions, with no UI
  tool.blood            metadata, state, messages and updates
  view.blood            what it draws
  logic_tests.blood
```

Each tool has its own `State`, `Msg`, `update` and `draw`. The registry wraps those in one enum, and the rest of the app only talks to the registry, so the core knows nothing about what a tool does.

Tools don't reach the system on their own. Text to copy goes into `oddkit.shared.Clipboard`, which the main loop writes. A tool that needs the time or random data says so in its `update` signature, with `needs { std.sys.Clock }` or `needs { std.sys.Random }`, and its tests provide fixed ones.

## Add a tool

1. Create `tools/<your_tool>/` with the namespace `oddkit.tools.<your_tool>`.
2. Write the processing in `logic.blood` as plain functions, and test them in `logic_tests.blood`.
3. In `tool.blood`, define `INFO`, `State`, `State.new`, `Msg` and `update`.
4. In `view.blood`, define `draw(s: State, mut v: ui.View<Msg>, t: oddkit.shared.Theme)`.
5. Register it in `core/registry.blood`: add it to `Tool`, `TOOLS`, `ToolStates` and `ToolMsg`. The compiler then points to each `match` that needs a new line.

There are two kinds of tool:

- **Standard tools** turn one text into another. Keep an `oddkit.shared.Workbench` in your state, and it handles input, output, copy, clear and the status line. `tools/base64/` is the shortest example.
- **Custom tools** draw what they need from `shared/components.blood`. `tools/number_converter/` is a small example, and `tools/text_diff/` a larger one.

## Privacy

The only file OddKit writes is its own settings, in `~/Library/Application Support/OddKit/settings.json` on macOS. It holds the theme choice. `package.blood` does not grant the `.Net` capability, so the compiler refuses OddKit code that uses Blood's network services.

## Limits of the tools

- **Unix Timestamp:** dates from 1677 to 2262, because Blood counts time in 64-bit nanoseconds. When a local time happens twice, as daylight saving ends, it means the first.
- **URL Encoder:** component style follows RFC 3986, so it also escapes `!`, `*`, `'`, `(` and `)`, which JavaScript's `encodeURIComponent` leaves alone.
- **Number Base:** -9223372036854775808 to 18446744073709551615. Negative numbers have a minus sign rather than two's complement.
- **JWT Decoder:** signed tokens only. It cannot read encrypted ones (JWE), and it never checks a signature.
- **Text Diff:** marks whole lines, not the words within them. It draws the first 400 rows and the first 400 characters of a line.
- **Regex Tester:** Blood's `regex` engine never backtracks, so it has no backreferences, lookbehind or general lookahead. A search stops after 1,000 matches or a quarter of a second, and very complex patterns on very long texts are refused. Matches are listed rather than highlighted, because Blood's text editor cannot color parts of its text.

## Limits of the platform

- Blood is pre-alpha and changes between releases, so OddKit is pinned to one version. Read `blood guide upgrading` before you raise the pin.
- Blood's `ui` does not report the system theme. OddKit asks macOS with the `defaults` command when it starts and when its window gains focus.
- `core/caret.blood` and `core/app.blood` use a few parts of `ui` that are public but meant for internal use, because `ui` has no call to scroll to the caret yet. Check these first after an upgrade.
- `blood build` produces a plain program. `scripts/bundle-macos.sh` wraps it in `dist/OddKit.app` with an icon and an ad-hoc signature. Sharing the app without macOS warnings needs a Developer ID signature and notarization, which the script does not do.
