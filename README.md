# ANSI Print 64

An ANSI and ANSImation viewer with a reusable headless backing cell grid emulator (`ANSIPrint.bi` / `ANSIPrint.bm`) and [SAUCE](https://www.acid.org/info/sauce/sauce.htm) metadata library (`SAUCE.bi` / `SAUCE.bm`) written in pure [QB64-PE](https://www.qb64phoenix.com/).

![Screenshot](screenshots/screenshot1.png)

## Features

- Pure QB64-PE implementation with no third-party dependencies
- Cross-platform support for Windows, Linux, and macOS
- Headless backing cell grid decoupled from a dirty-row, run-batched `_PRINTSTRING` renderer supporting both `SCREEN 0` and 4/8/32bpp graphics modes
- Legacy 16-color, 256-color, and 24-bit RGB support (including ISO 8613-6 colon SGR syntax and [PabloDraw](https://github.com/cwensley/pablodraw) 24bpp sequences)
- Full VT100/ANSI/xterm features: deferred wrap, dynamic scrollback, alternate screen (`?47` / `?1049`), scroll regions (`DECSTBM`), `ICH`/`DCH`/`IL`/`DL`/`SU`/`SD`, `HTS`/`TBC`/`CHT`/`CBT`, true 500 ms blinking vs. iCE colors (`?33`), `DECSC`/`DECSR`, `DECSCUSR`, `DECSTR`, `OSC 0/2` window titles, and `DSR`/`CPR`/`DA` replies
- Sanitized ANSI Music (`ESC[M...SO`) playback enabled by default, defaulting to non-blocking background (`MB`) audio unless `MF` is explicit, with per-instance and viewer toggles
- Accurate raw-byte-rate [ANSImation](http://www.roysac.com/ansianim.html) timing with live pause and baud presets
- Desktop-fitted window sizing with viewport panning across oversized grids and scrollback history
- Reusable multi-instance SAUCE library (`SAUCE.bi` / `SAUCE.bm`) with automatic canvas width, height, font height, and iCE colors selection
- Viewer supporting `.ans`, `.asc`, `.diz`, `.nfo`, and `.txt` files via command line, file dialog, or drag-and-drop

## Requirements

- [QB64-PE](https://github.com/QB64-Phoenix-Edition/QB64pe/releases/latest) 4.8.1 or newer
- GNU `make` (optional, for command-line builds)

## Building & Running

### Command Line

```sh
make
```

This builds `ANSIPrint64` (`ANSIPrint64.exe` on Windows) in the project root.

If `qb64pe` is not located in `.`, `../qb64pe`, `../QB64pe`, or `../QB64PE`, pass its directory explicitly:

```sh
make QB64PE_PATH=/path/to/qb64pe
```

To run the unit test suite:

```sh
make test
```

To remove build artifacts (including any `source/ANSIPrint64[.exe]` produced by compiling inside `source/`):

```sh
make clean
```

### QB64-PE IDE

Open [source/ANSIPrint64.bas](source/ANSIPrint64.bas) in the QB64-PE IDE and press `F5` to compile and run.

## Viewer Usage

```text
ANSIPrint64 [options] [file ...]
```

### Command-Line Options

| Option | Description |
| --- | --- |
| `-w`, `--width <n>` | Default text canvas width in characters (`1`–`999`, default `80`) |
| `-r`, `--rows <n>` | Default text canvas height in rows (`1`–`999`, default `25`) |
| `-f`, `--font <n>` | Default font height (`8`, `14`, or `16`, default `16`) |
| `-t`, `--text` | Render in native `SCREEN 0` 16-color text mode |
| `-c`, `--cursor <mode>` | Streaming cursor mode (`underline`, `block`, `bar`, or `hidden`) |
| `-k`, `--no-cursor-blink` | Use a steady cursor while streaming |
| `-s`, `--speed <n>` | Playback speed in raw bytes per second (`0`–`99999`, default `3600`; `0` = unlimited) |
| `-m`, `--no-music` | Disable ANSI Music and `BEL` audio |
| `-i`, `--no-sauce` | Ignore SAUCE metadata overrides (force configured defaults) |
| `-b`, `--blink` | Default to 500 ms text blinking (iCE colors `OFF`) |
| `-l`, `--scrollback <n>` | Maximum scrollback rows retained (`0` = unlimited) |
| `-n`, `--no-wrap` | Disable default right-margin auto-wrap (`DECAWM`) |
| `-x`, `--no-scroll` | Disable linefeed scrolling at the bottom row (ACiDView-style ANSImations) |
| `-h`, `--help`, `-?` | Show syntax help |

### Keyboard & Mouse Controls

All display, cursor, playback, and emulation options are configurable upfront in the classic DOS/BBS `80×25` main menu using either keyboard or mouse.

| Context | Control | Action |
| --- | --- | --- |
| Main menu | Arrows / `Tab` / `Shift+Tab` / Mouse | Navigate panels, settings, and buttons |
| Main menu | `◄`/`►` / `Left`/`Right` / Mouse wheel | Step/cycle focused option (`Shift` steps numeric fields by `10`/`100`) |
| Main menu | `0`–`9` / `Enter` / `Backspace` / Click value | Inline edit Width, Height, or Speed (`Enter` applies, `Esc` cancels) |
| Main menu | `Space` / `Enter` / Click | Toggle `[ON]`/`[OFF]`, cycle enums, or activate buttons |
| Main menu | `F1` / `O` / Click drop zone | Open file dialog (`.ans`, `.asc`, `.diz`, `.nfo`, `.txt`) |
| Main menu | `B` | Cycle BBS baud presets (Unlimited, `240`–`11520` B/s) |
| Main menu | `M` | Toggle ANSI Music ON/OFF |
| Main menu | `R` | Reset all options to factory defaults |
| Main menu | `H` / `?` | Show Help controls overlay |
| Viewer | `Space` | Pause / resume streaming |
| Viewer | `M` | Toggle ANSI Music ON/OFF live |
| Viewer | `B` | Cycle BBS baud presets live |
| Viewer | `+` / `-` | Adjust playback speed by `10` B/s live |
| Viewer | `Up` / `Down` / `Left` / `Right` | Pan viewport (including scrollback history) |
| Viewer | `PgUp` / `PgDn` | Scroll vertically by one page |
| Viewer | `Home` / `Ctrl+Home` | Jump to top-left / oldest scrollback row |
| Viewer | `End` | Jump to bottom and re-enable auto-follow |
| Viewer | `Shift+Delete` | Permanently delete the current file (with confirmation) |
| Any | Drag and drop | Open dropped files |
| Any | `Alt+Enter` | Toggle fullscreen |
| Any | `Esc` | Return / exit (or cancel edit / close Help overlay) |

## Library Usage

See [docs/API.md](docs/API.md) for integration instructions, full API signatures, and complete runnable QB64-PE examples for `ANSIPrint` and `SAUCE`.

## References

- [ANSI Escape Sequences](https://gist.github.com/fnky/458719343aabd01cfb17a3a4f7296797) by Christian Petersen
- [ANSI escape code](https://en.wikipedia.org/wiki/ANSI_escape_code) on Wikipedia
- [ANSI.SYS](https://en.wikipedia.org/wiki/ANSI.SYS) on Wikipedia
- [Console Virtual Terminal Sequences](https://learn.microsoft.com/en-us/windows/console/console-virtual-terminal-sequences) by Microsoft
- [ANSI.SYS Documentation](https://learn.microsoft.com/en-us/previous-versions/tn-archive/cc722862(v=technet.10)) by Microsoft
- [ANSI.SYS Documentation and Reference](http://www.roysac.com/learn/ansisys.html) by Carsten Cumbrowski
- [ANSIPLUS Escape Sequences](http://www.sweger.com/ansiplus/EscSeq.html) by Kristofer Sweger
- [NANSI.SYS Documentation](docs/references/nansi.txt) by Daniel Kegel
- [NNANSI.COM Documentation](docs/references/nnansi.txt) by Tom Almy
- [ANSI Color Codes](https://talyian.github.io/ansicolors/) by Jimmy Tang
- [SAUCE Specification](https://www.acid.org/info/sauce/sauce.htm) by Olivier "Tasmaniac" Reubens / ACiD
- [ANSI Music](docs/references/ansimtech.txt)
- Additional resources from <https://16colo.rs/>, <http://www.roysac.com/>, and <https://int10h.org/>

## Credits

- [Rick Christy (grymmjack)](https://github.com/grymmjack) for reporting issues, sharing resources, and contributing [artwork](https://16colo.rs/artist/grymmjack) used for testing.
- [Icon](https://www.iconarchive.com/artist/designcontest.html) by DesignContest.

## License

Licensed under the [MIT License](LICENSE.txt).
