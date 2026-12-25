"""Drives the editor on a pseudo-terminal: types, moves, saves and quits."""
import fcntl, os, pty, select, struct, subprocess, sys, tempfile, termios, time

edit = sys.argv[1]
path = os.path.join(tempfile.mkdtemp(), "note.txt")
with open(path, "w") as f:
    f.write("one\ntwo\n")
os.chmod(path, 0o600)

master, slave = pty.openpty()
fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
before = termios.tcgetattr(slave)
run = subprocess.Popen([edit, path], stdin=slave, stdout=slave, stderr=slave, close_fds=True)
shown = b""


def look(seconds):
    global shown
    end = time.time() + seconds
    while time.time() < end:
        if select.select([master], [], [], 0.05)[0]:
            shown += os.read(master, 65536)


def keys(text):
    os.write(master, text.encode())
    look(0.4)


look(1.0)
assert b"two" in shown, shown
assert termios.tcgetattr(slave) != before, "the terminal is not in raw mode"
keys("a\u00f1o ")
keys("\x1b[B\x1b[F")  # down, end
keys("!\r\x7f")  # a new line and backspace
fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 120, 0, 0))
shown = b""
look(0.6)
assert b"\x1b[40;" in shown, "it does not notice the new size"
keys("\x13")
assert b"Saved" in shown
keys("\x11")
assert run.wait(5) == 0
assert termios.tcgetattr(slave) == before, "the terminal is not as it was"
with open(path, encoding="utf8") as f:
    text = f.read()
assert text == "a\u00f1o one\ntwo!\n", repr(text)
assert os.stat(path).st_mode & 0o777 == 0o600

# On a line, then a click, and out.
run = subprocess.Popen([edit, "+2", path], stdin=slave, stdout=slave, stderr=slave, close_fds=True)
shown = b""
look(1.0)
assert b"Ln 2, Col 1" in shown, shown
keys("\x1b[<0;6;1M")
assert b"Ln 1, Col 2" in shown, shown
keys("\x11")
assert run.wait(5) == 0

# The quiet bar, that says when the lines wrap.
run = subprocess.Popen([edit, "--bar", "--origin=This PC", path], stdin=slave, stdout=slave, stderr=slave, close_fds=True)
shown = b""
look(1.0)
assert b"This PC" in shown and b"Wrap: off" in shown, shown
shown = b""
keys("\x1b[20~")
assert b"Wrap: on" in shown, shown
keys("\x11")
assert run.wait(5) == 0

# Another editor shows what is typed here before it is saved, and closes with this one.
shared = path + ".mirror"
run = subprocess.Popen([edit, "--mirror=" + shared, path], stdin=slave, stdout=slave, stderr=slave, close_fds=True)
look(0.6)
seen, side = pty.openpty()
fcntl.ioctl(side, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
view = subprocess.Popen([edit, "--view=" + shared, path], stdin=side, stdout=side, stderr=side, close_fds=True)
look(0.8)
assert os.stat(shared).st_mode & 0o777 == 0o600
keys("unsaved ")
look(0.5)
assert "unsaved a\u00f1o" in os.read(seen, 65536).decode(errors="replace")
keys("\x11\x11")
assert run.wait(5) == 0 and view.wait(5) == 0 and not os.path.exists(shared)
print("ok: typed, moved, resized, saved and left the terminal as it was")
