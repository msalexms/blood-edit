<p align="center"><img src=".github/header.svg" alt="blood-edit: a terminal text editor for code, logs and very big files" width="100%"></p>

# blood-edit

[![CI](https://github.com/msalexms/blood-edit/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/msalexms/blood-edit/actions/workflows/test.yml) [![Release](https://img.shields.io/github/v/release/msalexms/blood-edit?color=d3202f)](https://github.com/msalexms/blood-edit/releases) ![Blood 0.0.26](https://img.shields.io/badge/Blood-0.0.26-d3202f) ![Platforms](https://img.shields.io/badge/platform-Linux%20%7C%20Windows-grey) [![Licence: MIT](https://img.shields.io/badge/licence-MIT-grey)](LICENSE)
[![BloodPkg](https://bloodpkg.org/badge/msalexms/blood-edit.svg)](https://bloodpkg.org/pkg/msalexms/blood-edit/)

**A full-screen terminal text editor for Windows and Linux, written in Blood.**

```sh
edit [OPTIONS] <path>
```

A path with nothing there opens an empty document that is created on the first save. It works by itself in any terminal, or inside of another program that draws the window around it.

## Features

- Code with syntax colours, indentation by file, comments, bookmarks and find and replace.
- Logs: follow them as they grow, go to a time, jump between errors, list only the lines with a text, and move several together by time.
- Files of any size: over 10 MB only a part is in memory at a time.
- JSON laid out, and CSV and TSV as tables.
- Up to 10 MB, saving never leaves half a file, and it warns when it changed on disk meanwhile.
- Made to be embedded: a quiet bar, the state of the file in the title, and a second view of the same text.

## Build

Requires Blood 0.0.26, and on Windows, Windows 10 or later. With Blood 0.0.23, use [`v0.22.0`](https://github.com/msalexms/blood-edit/tree/v0.22.0); with Blood 0.0.19, [`v0.20.0`](https://github.com/msalexms/blood-edit/tree/v0.20.0). Blood is pre-alpha, so expect this program to change with it.

```sh
blood pkg lock
blood build edit.main -o edit      # edit.exe on Windows
```

## Options

| Option | Does |
| --- | --- |
| `+LINE` | Opens on that line |
| `--spaces=N` | Indents with N spaces, from 1 to 16; 4 when nothing is said |
| `--tabs`, `--tabs=N` | Indents with tabs, N columns wide, from 1 to 16; 4 when nothing is said |
| `--syntax=NAME` | The language, such as `Rust`, whatever the file is called |
| `--no-indent` | Enter doesn't keep the indentation |
| `--wrap` | Long lines go on in the next row |
| `--trim` | Saving drops the spaces and tabs at the end of each line |
| `--final-newline` | Saving ends the text with a line break |
| `--positions=FILE` | Opens each file on the line where it was left, kept in `FILE` for the last 300. `+LINE` wins |
| `--sync=FILE` | Editors started with the same `FILE` can move together by time: F6 |
| `--mirror=FILE`, `--view=FILE` | Two editors on the same file: the one with `--view` shows, read-only, what the one with `--mirror` has, also before it is saved, and closes with it. `FILE` must be the same for both, and one that doesn't exist: the text is there while there is a view, readable only by the user. A program that shows it can also change it: see [below](#changes-from-outside) |
| `--bar` | One quiet row at the foot instead of the status and the keys, for an editor inside of another program: the place, the selection, the bookmarks, the indentation, the wrap, the language, the encoding and the line ending. A press on the wrap or the bookmarks works. The title of the terminal is then the name of the file, after `●` with changes to save or `▶` while it is followed |
| `--outside` | As `--bar`, but all the rows are text: the bar, and what is asked to find, replace or go to, go after the title of the terminal for the program around the editor to draw them. See [below](#a-bar-outside) |
| `--rule-color=RRGGBB` | A line of that colour between the numbers and the text |
| `--code-colors=RRGGBB,…` | Twelve colours: comments, strings, numbers, keywords, functions, types, keys, signs, headings, errors, warnings and what went well; without it, those of the terminal |
| `--mark-color=RRGGBB` | The colour behind what is selected, which then keeps its own colours; without it, it is reversed |
| `--accent=RRGGBB` | The colour of the bytes that are not letters in the view of the bytes |
| `--origin=TEXT`, `--origin-color=RRGGBB` | What the bar says about where the file is from |
| `--lists=FOLDER` | Ctrl+T in a list of lines leaves it as a file in this folder, such as `ERROR - app.log`, for the program around the editor to open it apart |
| `--read-only` | To look at the file, not to change it |
| `--blank` | Only the name of the file, until it is closed: for a terminal that draws it itself, as a picture |
| `--no-numbers` | No line numbers |
| `--no-map` | No column that maps errors and bookmarks |
| `--line-color=RRGGBB` | The colour behind the line of the cursor; none when it is not given |

A file that already indents with tabs gets tabs whatever the options say. The path is always the last argument.

## Keys

| Key | Does |
| --- | --- |
| Ctrl+S | Save |
| Ctrl+Q, Ctrl+W | Quit; with unsaved changes, press it twice |
| Ctrl+Z, Ctrl+Y | Undo, redo |
| Ctrl+F | Find (ASCII case ignored). Enter or Down: next; Up: previous; Esc: close |
| Ctrl+H | Replace (case-sensitive): `y` or Enter replaces, `n` skips, `a` replaces all, Esc stops |
| Ctrl+G | Go to a line, or to a time in a log (`06:55`, `17/12/2026 06:55:30`) |
| Ctrl+L | List only the lines with a text (`ERROR \| WARN` for either). Enter goes to the line, Esc goes back |
| Ctrl+T | Follow the file: what is added shows by itself while the cursor is on the last line. Read-only until Ctrl+T again |
| F8, Shift+F8 | Next and previous line with an error: a word such as `ERROR`, `fatal` or `exception` |
| F7, Shift+F7 | The same with warnings |
| F6 | Move together with the other editors that share `--sync=FILE`: when the cursor of one lands on a line of a log with another time, the rest go to that time. F6 again, in any of them, stops it |
| Ctrl+F2 | Put or remove a bookmark on the line; it follows its line while you edit |
| F2, Shift+F2 | Next and previous bookmark |
| F9 | Wrap long lines or scroll them sideways. Wrapped, the vertical keys move by rows and Home and End by whole lines |
| Ctrl+C, Ctrl+X, Ctrl+V | Copy, cut, paste; without a selection, the whole line. What is copied also goes to the clipboard of the system, in terminals that let programs do it (OSC 52) |
| Ctrl+A | Select all |
| Ctrl+D | Duplicate the selected lines |
| Ctrl+K | Delete the selected lines |
| Tab, Shift+Tab | Indent, outdent |
| Ctrl+/ | Comment or uncomment the selected lines, as the language of the file does |
| Alt+Up, Alt+Down | Move the selected lines |
| F4 | A `.csv` or `.tsv` file as a table, up to 10,000 rows. Enter goes to the row in the file, F4 or Esc goes back |
| F3 | Read the file in another text encoding: Up and Down go through them, or type its name |
| Shift+F3 | Save the file in another text encoding |
| Ctrl+B | The bytes of the file as they are on disk, in hexadecimal |
| F5 | Lay out JSON with one value per line. Numbers and strings stay as they were written |
| Arrows, Home, End, PgUp, PgDn | Move; with Shift, select |
| Ctrl+T in a list | With `--lists`, keep the list as a file of its own |
| Ctrl+Left, Ctrl+Right, Ctrl+Home, Ctrl+End | Word and document movement |
| Delete, Ctrl+Delete | Delete a character or a word forward |
| Alt+Backspace | Delete the word before |

## Mouse

Click to place the cursor, drag or Shift+click to select, and use the wheel to scroll. A click on the line numbers puts or removes a bookmark. While the editor has the mouse, most terminals select text themselves if you hold Shift.

When a log or a file with bookmarks doesn't fit on the screen, the last column is a map of the whole file: red for errors, yellow for warnings, blue for bookmarks and a thin line for the part on the screen. Click on it to go there. A log over 1 MB is mapped only while it is read-only, and a file over 10 MB is mapped only for the part in memory.

## Pasting

Text pasted by the terminal itself (bracketed paste) is inserted as it is, without auto-indent. Many terminals keep Ctrl+V for that, and then it pastes the clipboard of the system. Ctrl+Backspace sends the same byte as Ctrl+H, so it opens Replace.

## Changes from outside

A program around the editor that shows the text of `--mirror=FILE` in its own way can also change it: it writes `FILE.put` with the byte where the change starts and how many bytes it replaces, a line break, those bytes as they are now and the new ones. To tick a box at the byte 5: `5 3`, a line break, `[ ][x]`. The editor does it as one change that Ctrl+Z undoes and removes the file; if the text there is another one, nothing changes.

## A bar outside

With `--outside` the title of the terminal is the name of the file and then three parts, each after `␟`: the pieces of the left of the bar, those of the right and what is being asked. Each piece comes after `␞` and starts with a letter that says what it is: `P` place, `X` selected, `R` read-only, `L` live, `B` bookmarks, `M` modified, `N` note, `O` origin, `K` keep, `Z` size, `I` indentation, `W` wrap, `G` language, `E` encoding and `C` line ending. The question is its letter and what is typed: `F` find, `R` replace, `W` with, `A` ask, `G` go to, `L` lines, `O` reopen, `S` save with an encoding and `B` go to a byte. On the left there can also be `V`, with the first and last byte of the part of a big file, its size, the first row on the screen, how many fit and how many there are; `F`, the first line in sight of a Markdown without line numbers; `Q`, that the file changed on disk; and `T`, something told for a moment.

The program answers with keys: the same ones as in the editor. While looking for a text, Ctrl+E tells capitals from small letters, Ctrl+H goes to replace and back, Ctrl+L lists the lines and Ctrl+A replaces every match.

It can also give orders: Ctrl+Shift+F12, the order and Enter.

| Order | Does |
| --- | --- |
| `wrap=1`, `numbers=1`, `map=1`, `indent=1` | Turns each one on, or off with `0` |
| `tint=RRGGBB` | The colour behind the line of the cursor, or none |
| `spaces=N`, `tabs=N` | What a level is |
| `saving=tn` | On saving, `t` drops the blanks at the end of the lines and `n` ends with a line break |
| `syntax=NAME` | The language, or `auto` for that of the file |
| `open=NAME`, `save=NAME` | Reads the file again, or saves it, in an encoding |
| `at=BYTE`, `top=LINE`, `earlier`, `later` | Goes to a part of a big file |
| `reload`, `overwrite`, `dismiss` | What to do with a file that changed on disk |
| `text` | Shows as text a file that opened as bytes |

## Files that come in pieces

A big file of another computer doesn't have to be brought whole. The program around the editor makes a folder `PATH.far` beside an empty file `PATH`, and brings what the editor asks for in pieces of 256 KB. What each file of the folder is for is at the start of [far.blood](far.blood).

## Colours

Code is highlighted according to the file name, or else its first lines; `.txt`, `.text`, `.csv` and `.tsv` stay plain. Only the terminal's own 16 colours are used, so they follow its theme, unless `--code-colors` gives others. Selected text is shown reversed and without colour, or over `--mark-color`. Multi-line comments and strings are followed from the top of the file; an edit recomputes only from the changed line to the bottom of the screen.

## Files

- Files of at most 10 MB are opened whole. UTF-8 and UTF-16 are recognised; other text is read as Windows-1252, or as what F3 says, and is saved as it was read. A character that the encoding doesn't have stops the save and leaves the file untouched.
- A file that isn't text opens as bytes: 16 in a row with their offset and their characters, the first 64 MB of it, read-only. The arrows move, Ctrl+G goes to an offset (`0x1F40` or `8000`), Ctrl+C copies the selected bytes in hexadecimal, and Esc or Ctrl+B go back to the text if there is one.
- A bigger file opens at its end. 1 MB of it is in memory at a time, and the window follows the cursor. With changes the window stays where it is until you save or undo them. Finding, going to a line or time and listing lines read the whole file; the editor does not answer meanwhile (about 4 seconds per GB here).
- Saving a part of a big file writes it in the file itself, and moves what comes after if the length changed: up to the whole file is written again, and stopping it halfway damages it. It is refused if that part changed on disk meanwhile. A part with bytes that are not UTF-8, or with both kinds of line breaks, is read-only.
- Saving any other file writes a temporary file beside the target and renames it over it. A symbolic link is followed.
- CRLF and LF are kept, as is a byte order mark. A file that mixes both is warned about, and saving writes CRLF everywhere.
- A read-only file is not replaced. On Linux the new file keeps the permissions of the old one.
- If the file changed on disk since it was read, the first Ctrl+S only warns.
- Control characters, escape sequences and bidirectional overrides in a file are shown as `^X` or `�`, never sent to the terminal.

## Input that is not a console

When stdin is not a terminal, it is left as it is and the bytes are read as typed keys, on an 80 by 24 screen when stdout is not a terminal either. At the end of input the editor exits, with status 2 if there are unsaved changes. Exit status 1 means the file was refused or the arguments were wrong.

## Limits

- A list of lines stops at 10,000. Following looks at the file size about once a second, so a change that keeps the size is not seen.
- One file, one cursor, no split views.
- Widths are per character, not per grapheme cluster: emoji joined with skin tones or zero-width joiners may put the cursor off on their line. Zero-width joiners are shown as `�`.
- Highlighting is a line scanner, not a parser, so it is approximate. Lines over 20,000 bytes are shown without colours. The language is picked when the file is opened.
- Bookmarks are not saved, and files over 10 MB have none.
- There is no recovery file: closing the terminal loses unsaved changes, and a crash can leave the terminal in raw mode (`reset` fixes it on Linux).
- A save replaces the file, so on Windows its custom permissions and alternate data streams are not carried over, nor on Linux its owner, ACLs and extended attributes.
- Each key works on a copy of the text: near the 10 MB limit a key takes tens of milliseconds.

## Development

```sh
blood test
powershell -ExecutionPolicy Bypass -File e2e.ps1
```

`.github/example.sh` does the same on Linux, on a pseudo-terminal. `e2e.ps1` builds `edit.exe`, drives it through stdin against files under `%TEMP%` and compares the saved bytes. `-Blood` names the compiler command and `-NoBuild` reuses the built program.

## Related

The editor is the front end of libraries that can be used on their own:

- [blood-editor](https://github.com/msalexms/blood-editor): the buffer, the selection and the operations on lines.
- [blood-highlight](https://github.com/msalexms/blood-highlight): the colours.
- [blood-logtime](https://github.com/msalexms/blood-logtime) and [blood-filesearch](https://github.com/msalexms/blood-filesearch): times and searches in big files.
- [blood-console](https://github.com/msalexms/blood-console): the terminal it runs in.

## Licence

MIT, see [LICENSE](LICENSE).
