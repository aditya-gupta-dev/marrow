"""Components for marrow, in its own look: an icon in the bar and a section behind it.

    import marrow

    count = 0

    def add():
        global count
        count += 1

    def view(ui):
        ui.bar(count)
        ui.title(f"Pressed {count} times")
        ui.button("Press", add)

    marrow.Component("counter", "Counter", icon="plus").run(view)

`view` says everything there is to show. It runs again after every click, drag or typed line, and
marrow paints what differs. Everything runs on one thread. Needs nothing but Python and marrow.
"""
import os
import selectors
import socket
import subprocess
import sys
import time

__all__ = ["Component", "Refused", "call"]


class Refused(Exception):
    """marrow does not take this component, for instance because it is already running."""


def call(*command):
    """Runs a program, waits for it, and returns what it printed, or "" if it failed."""
    try:
        return subprocess.run([str(c) for c in command], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True).stdout.strip()
    except OSError:
        return ""


def _word(x):
    if x is None or x is False:
        return "0" if x is False else ""
    return "1" if x is True else "".join(" " if c < " " else c for c in str(x))


def _level(x):
    return None if x is None else round(min(1.0, max(0.0, x)) * 1000)


class UI:
    """One scene. `open` says whether the section is on screen right now."""

    def __init__(self, open):
        self.open = open
        self._lines = ["begin"]
        self._does = {}

    def _put(self, *words):
        self._lines.append("\t".join(_word(w) for w in words))

    def _id(self, kind, name, does, alt=None, take=None):
        if does is None and alt is None:
            return ""
        base = id = f"{kind}:{_word(name)}"
        n = 1
        while id in self._does:
            n += 1
            id = f"{base}#{n}"
        self._does[id] = (does, alt, take)
        return id

    def bar(self, text="", icon="", level=None, on=False, alt=None, scroll=None):
        """What the bar shows. `alt` is a right-click; `scroll` is given 1 for up and -1 for down."""
        self._put("bar", icon, text, _level(level), on)
        self._does["bar"] = (scroll, alt, int)

    def hide(self):
        """Nothing in the bar for now."""
        self._put("hide")

    def switch(self, word, on, change):
        """The switch in the corner; `change` is given the new state."""
        self._put("switch", self._id("switch", "", lambda: change(not on)), on, word)

    def heading(self, text):
        self._put("heading", text)

    def text(self, text):
        self._put("text", text)

    def title(self, text, more=""):
        self._put("title", text, more)

    def pair(self, left, right):
        self._put("pair", left, right)

    def empty(self, text):
        """The face, for when there is nothing to show."""
        self._put("empty", text)

    def row(self, name, click=None, more="", icon="", on=False, alt=None):
        self._put("row", self._id("row", name, click, alt), icon, name, more, on)

    def choice(self, name, on, click=None):
        self._put("choice", self._id("choice", name, click), name, on)

    def level(self, value, change=None, icon="", more=""):
        """A level from 0 to 1. With `change` it can be dragged, and `change` is given the new one."""
        self._put("level", self._id("level", "", change, take=lambda v: int(v) / 1000), icon, _level(value), more)

    def button(self, name, click, icon="", on=False, alt=None):
        """`on` makes it the one that stands out."""
        self._put("button", self._id("button", name, click, alt), icon, name, on)

    def field(self, ask, enter, secret=False):
        """Somewhere to type; `enter` is given the text."""
        self._put("field", self._id("field", ask, enter, take=str), ask, secret)


class Component:
    def __init__(self, name, title="", icon=""):
        self._hello = "\t".join(["hello", "1", _word(name), _word(title), _word(icon)]) + "\n"
        self._sock = None
        self._in = b""
        self._open = False
        self._does = {}
        self._sent = None
        self._sel = selectors.DefaultSelector()
        self._wake_r, self._wake_w = os.pipe2(os.O_NONBLOCK | os.O_CLOEXEC)
        self._sel.register(self._wake_r, selectors.EVENT_READ, self._woken)
        self._followed = []

    def refresh(self):
        """Shows the view again. May be called from any thread."""
        try:
            os.write(self._wake_w, b"!")
        except BlockingIOError:
            pass

    def follow(self, command, line):
        """Keeps the shell command `command` running, and gives each line it prints to `line`."""
        self._followed.append([command, line, None, b"", 0.0])

    def run(self, view, every=0, open_every=0):
        """Shows `view` for good. Waits for marrow when it is not running.

        `every` and `open_every` run the view again after that many seconds: always, or only while
        the section is open.
        """
        dial_at = tick_at = 0.0
        while True:
            now = time.monotonic()
            if self._sock is None and now >= dial_at:
                self._dial()
                dial_at = now + 2
            waits = [] if self._sock else [dial_at]
            for f in self._followed:
                if f[2] is None:
                    if now >= f[4]:
                        self._start(f)
                    else:
                        waits.append(f[4])
            gap = min((s for s in (every, open_every if self._open else 0) if s), default=0)
            if gap:
                tick_at = min(tick_at, now + gap)
                if now >= tick_at:
                    tick_at = now + gap
                    self._dirty = True
                waits.append(tick_at)
            if self._sock and self._dirty:
                self._show(view)
                continue
            for key, _ in self._sel.select(max(0.0, min(waits) - now) if waits else None):
                key.data()

    def _woken(self):
        os.read(self._wake_r, 4096)
        self._dirty = True

    def _dial(self):
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        try:
            s.connect(os.path.join(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"), "marrow-components.sock"))
            s.sendall(self._hello.encode())
        except OSError:
            s.close()
            return
        self._sock, self._in, self._open, self._sent, self._dirty = s, b"", False, None, True
        self._sel.register(s, selectors.EVENT_READ, self._hear)

    def _hang_up(self):
        self._sel.unregister(self._sock)
        self._sock.close()
        self._sock, self._open = None, False

    def _show(self, view):
        self._dirty = False
        ui = UI(self._open)
        view(ui)
        self._does = ui._does
        scene = "\n".join(ui._lines + ["end", ""])
        if scene != self._sent:
            self._sent = scene
            try:
                self._sock.sendall(scene.encode("utf-8", "replace"))
            except OSError:
                pass  # marrow may have said why before it hung up; that is read first

    def _hear(self):
        try:
            got = self._sock.recv(65536)
        except OSError:
            got = b""
        if not got:
            return self._hang_up()
        *lines, self._in = (self._in + got).split(b"\n")
        said = [l.decode("utf-8", "replace").split("\t") + ["", ""] for l in lines]
        last = {w[1]: i for i, w in enumerate(said) if w[0] == "set"}
        for i, (what, id, value, *_) in enumerate(said):
            if what == "set" and last[id] != i:
                continue
            self._dirty = True
            if what == "refused":
                raise Refused(id)
            if what == "error":
                print("marrow:", id, file=sys.stderr)
            elif what in ("open", "close"):
                self._open = what == "open"
            elif id in self._does:
                does, alt, take = self._does[id]
                if what == "alt":
                    does = alt
                if does:
                    does(take(value)) if take and what != "alt" else does()

    def _start(self, f):
        # setpriv: it should not outlive this program, however this program ends.
        p = subprocess.Popen(["setpriv", "--pdeathsig", "TERM", "sh", "-c", f[0]], stdout=subprocess.PIPE, stdin=subprocess.DEVNULL)
        f[2], f[3] = p, b""
        self._sel.register(p.stdout, selectors.EVENT_READ, lambda: self._line(f))

    def _line(self, f):
        got = os.read(f[2].stdout.fileno(), 65536)
        if not got:
            self._sel.unregister(f[2].stdout)
            f[2].stdout.close()
            f[2].wait()
            f[2], f[4] = None, time.monotonic() + 5
            return
        *lines, f[3] = (f[3] + got).split(b"\n")
        for l in lines:
            f[1](l.decode("utf-8", "replace"))
            self._dirty = True

    _dirty = True
