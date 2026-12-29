# Changelog

## 0.22.1

For Blood 0.0.26. It does the same as 0.22.0, which is the one for Blood 0.0.23.

## 0.22.0

- `--code-colors`: the colours of each kind of word, for a program whose theme has its own. It can change them, and those of the selection, while the file is open.
- Alt+Backspace erases the word before the cursor, as Ctrl+Backspace does.

## 0.21.0

For Blood 0.0.23. With Blood 0.0.19, use 0.20.0.

- With `--outside`, the program around the editor can give it orders: wrap, indentation, language, encodings, how it is saved, a part of a big file, and reading again or writing over a file that changed.
- With `--outside`, a file that changed on disk since it was opened is a question with its own letter, and what is told for a moment has another.
- A file of another computer, too big to bring whole, is edited in pieces that the program around the editor brings.
- `--tabs=N`: a level is a tab of N columns. `--syntax=NAME`: the language, whatever the file is called.
- Line numbers in a big file, also after going to a part of it.
- `--positions` works with files over 10 MB too.

## 0.20.1

For Blood 0.0.23. It does the same as 0.20.0, which is the one for Blood 0.0.19.

## 0.20.0

- `--outside`: every row is text, and the bar and the questions go with the title of the terminal, for the program around the editor to draw them. While looking for a text there, Ctrl+E tells capitals from small letters, Ctrl+H goes to replace and back, and Ctrl+A replaces every match at once.
- `--rule-color=RRGGBB`: a line between the numbers and the text.
- `--mark-color=RRGGBB`: what is selected keeps its colours over that one instead of being reversed.
- `--accent=RRGGBB`: the colour of the bytes that are not letters in the view of the bytes.

## 0.19.3

For Blood 0.0.23. It does the same as 0.19.2, which is the one for Blood 0.0.19.

## 0.19.2

- Fixed: with `--read-only`, and in a file with bytes that its encoding doesn't have, following the file and stopping (Ctrl+T twice) let it be changed, and saving could spoil those bytes. A big file could be changed from the start.
- Fixed: choosing a row in the table of a file of more than 10 MB went to another one.
- The wheel goes by rows when long lines are wrapped, so that a line longer than the screen can be read.
- Searching finds `Ñ` with `ñ`, and the other letters with an accent of Latin-1.
- Quicker on files of several megabytes.

## 0.19.1

For Blood 0.0.23. It does the same as 0.19.0, which is the one for Blood 0.0.19.

## 0.19.0

- With `--mirror=FILE`, the program around the editor can change the text: it leaves the change in `FILE.put`. It can be undone as any other.

## 0.18.0

- Text in other encodings opens, and is saved as it was read: UTF-16, Windows and ISO code pages, Shift JIS, GBK and the rest of [textcodec](https://github.com/msalexms/blood-textcodec). F3 reads the file in another one and Shift+F3 saves it in another one. The status says which.
- A file that isn't text opens as bytes in hexadecimal, and Ctrl+B shows those of any file.

## 0.17.0

- `--lists=FOLDER`: a list of lines (Ctrl+L) can be kept as a file of its own there, with Ctrl+T or a press on the bar, for the program around the editor to open it apart.
- `--read-only`: opens a file to look at it.
- JSON comments are coloured, and the URLs in CSS are no longer taken for comments.

## 0.16.1

- With wrapped lines, an editor that follows another by time (F6) scrolls to where it goes.
- Two editors that keep their place at the same moment no longer lose one of them.

## 0.16.0

- `--bar`: one quiet row at the foot instead of the status and the keys, for an editor inside of another program. It says the place, the selection, the bookmarks, the changes, the indentation, the language and the line ending; a press on the wrap or the bookmarks works. `--origin=TEXT` and `--origin-color=RRGGBB` say in it where the file is from. The title of the terminal is the name of the file, after `●` with changes to save or `▶` while it is followed.

## 0.15.0

- `--mirror=FILE` and `--view=FILE`: a second editor that shows what the first one has, also before it is saved, and closes with it.

## 0.14.0

- What is copied or cut also goes to the clipboard of the system, with OSC 52.
- Ctrl+K deletes the selected lines.

## 0.13.1

- Ctrl+S writes the file also when nothing changed, for a program that sends it somewhere else on each save.

## 0.13.0

- A file that another program changes is read again, unless there are unsaved changes. The cursor stays on its line.

## 0.12.0

- `--blank` keeps an empty screen with the name of the file until Ctrl+W, Ctrl+Q or Esc, for terminals that draw the file themselves, as with a picture.

## 0.11.0

- Files over 10 MB can be edited: the part on the screen is changed and saved in its place, and the rest of the file stays as it is.
- F5 lays out JSON, keeping numbers and strings as they were written.
- F4 shows a CSV or TSV file as a table. Enter goes to the row in the file.
- Ctrl+/ comments and uncomments lines, and Alt+Up and Alt+Down move them.
- `--line-color=RRGGBB` puts a colour behind the line of the cursor, and `--no-map` leaves out the column of errors and bookmarks.

## 0.10.1

- The place of a file is kept also when it moved because of another editor.

## 0.10.0

- Several logs can move together by time: start the editors with the same `--sync=FILE` and press F6.
- `--positions=FILE` is kept while reading, not only on leaving, so closing the terminal doesn't lose the line.

## 0.9.0

- `--positions=FILE` remembers the line on which each file was left, and opens it there again.

## 0.8.1

- Ctrl+W closes too.

## 0.8.0

- Long lines can go on in the next row instead of scrolling sideways: `--wrap`, or F9 while editing.
- `--spaces=N`, `--tabs` and `--no-indent` say how to indent, `--trim` and `--final-newline` tidy the text on each save, and `--no-numbers` takes the line numbers away.
- The number of the cursor's line stands out.

## 0.7.0

- `edit +LINE <path>` opens the file on that line.
- F8 and Shift+F8 go to the next and previous error of a log, F7 and Shift+F7 to the warnings, also in files over 10 MB.
- Bookmarks: Ctrl+F2 or a click beside the text puts one, F2 and Shift+F2 visit them.
- A one-column map at the right edge shows where the errors, warnings and bookmarks are. Click on it to go there.
- The mouse places the cursor, selects and scrolls.

## 0.6.0

- Linux, with [blood-console](https://github.com/msalexms/blood-console) 0.1.0. Saving keeps the permissions of the file.

## 0.5.0

- Ctrl+T follows a file as it grows.

## 0.4.0

- Files over 10 MB open read-only, through a window that follows the cursor.
- Ctrl+L lists the lines with a text, with [blood-filesearch](https://github.com/msalexms/blood-filesearch) 0.1.0.

## 0.3.0

- Ctrl+G also takes a time and goes to the first log line at or after it, with [blood-logtime](https://github.com/msalexms/blood-logtime) 0.1.0.

## 0.2.2

- The status row keeps the end of a long path, so the file name stays visible.

## 0.2.1

- blood-editor 0.1.1: fast search and movement.

## 0.2.0

- Syntax highlighting in the terminal's 16 colours, with [blood-highlight](https://github.com/msalexms/blood-highlight) 0.1.0.

## 0.1.0

First version.
