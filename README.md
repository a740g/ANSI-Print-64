# ANSI Print 64

An ANSI and ANSImation viewer with a reusable headless backing cell grid emulator (`ANSIPrint.bi` / `ANSIPrint.bm`) and [SAUCE](https://www.acid.org/info/sauce/sauce.htm) metadata library (`SAUCE.bi` / `SAUCE.bm`) written in pure [QB64-PE](https://www.qb64phoenix.com/).

![Screenshot](screenshots/screenshot1.png)
![Screenshot](screenshots/screenshot2.png)
![Screenshot](screenshots/screenshot3.png)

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
| `-w`, `--width <n>` | Default text canvas width in characters (`>= 1`, default `80`) |
| `-h`, `--height <n>` | Default text canvas height in characters (`>= 1`, default `25`) |
| `-f`, `--fontheight <n>` | Default font height (`8`, `14`, or `16`, default `16`) |
| `-s`, `--speed <n>` | Playback speed in raw bytes per second (`0`–`99999`, default `3600`; `0` = unlimited) |
| `-n`, `--nomusic` | Disable ANSI Music playback |
| `-?` | Show syntax help |

### Keyboard & Window Controls

| Context | Control | Action |
| --- | --- | --- |
| Welcome screen | `F1` | Open file dialog (`.ans`, `.asc`, `.diz`, `.nfo`, `.txt`) |
| Welcome screen | `F` | Toggle font height (`8` / `16`) |
| Welcome screen | `Up` / `Down` | Adjust default canvas height |
| Welcome screen | `Left` / `Right` | Adjust default canvas width |
| Welcome screen | `+` / `-` | Adjust playback speed by `10` B/s |
| Welcome screen | `B` | Cycle BBS baud presets (Unlimited, `240`–`11520` B/s) |
| Welcome screen | `M` | Toggle ANSI Music ON/OFF (shown in window title) |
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
| Any | `Esc` | Return / exit |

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
