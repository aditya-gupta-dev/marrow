# Components

A component is an ordinary program that adds an icon to marrow's bar and a section behind it. It says
what there is to show; marrow lays it out, paints it in its own look, moves it, and handles the
pointer and the keyboard. The libraries need nothing but their language's standard library.

![A music player](../docs/images/music.png)

## A whole component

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

Run it while marrow runs, and the icon is there. `marrow counter` opens its section and
`marrow counter press` presses the button, so either can go on a key. It waits when marrow is not
running, comes back to it when it is, and its icon goes when the program ends.

The view runs again after everything that happens to it. Do not change what is on screen; change your
own state, and say again what there is to show. Views and handlers run one at a time.

## What a section can hold

| Python | Go | Rust |
| --- | --- | --- |
| `ui.bar(text, icon=, level=, on=, alt=, scroll=)` | `ui.Bar(text).Icon().Level().On().Alt().Scroll()` | `ui.bar(text).icon().level().on().alt().scroll()` |
| `ui.hide()` | `ui.Hide()` | `ui.hide()` |
| `ui.switch(word, on, change)` | `ui.Switch(word, on, change)` | `ui.switch(word, on, change)` |
| `ui.heading(text)`, `ui.text(text)` | `ui.Heading(text)`, `ui.Text(text)` | `ui.heading(text)`, `ui.text(text)` |
| `ui.title(text, more)`, `ui.pair(left, right)` | `ui.Title(text, more)`, `ui.Pair(left, right)` | `ui.title(text, more)`, `ui.pair(left, right)` |
| `ui.row(name, click, more=, icon=, on=, alt=)` | `ui.Row(name, click).More().Icon().On().Alt()` | `ui.row(name).click().more().icon().on().alt()` |
| `ui.choice(name, on, click)` | `ui.Choice(name, on, click)` | `ui.choice(name, on, click)` |
| `ui.level(value, change, icon=, more=)` | `ui.Level(value, change).Icon().More()` | `ui.level(value).change().icon().more()` |
| `ui.button(name, click, icon=, on=, alt=)` | `ui.Button(name, click).Icon().On().Alt()` | `ui.button(name, click).icon().on().alt()` |
| `ui.field(ask, enter, secret=)` | `ui.Field(ask, enter).Secret()` | `ui.field(ask, enter).secret()` |
| `ui.empty(text)` | `ui.Empty(text)` | `ui.empty(text)` |

Levels go from 0 to 1. `alt` is the right button. `on` marks what is chosen, playing or connected.
`ui.open` says whether the section is on screen, so that work nobody sees can be left out.

Icons: `speaker mic sun keyboard wifi bluetooth battery bolt bell lock headphones close wire phone
tick mouse note play pause stop next previous plus minus clock folder cloud search drop chip`.

## When something changes by itself

| | Python | Go | Rust |
| --- | --- | --- | --- |
| Each line a command prints | `c.follow(command, line)` | `c.Follow(command, line)` | `.follow(command, line)` |
| Every few seconds | `c.run(view, every=5)` | `c.Every = 5 * time.Second` | `.every(5.0)` |
| The same, only while open | `c.run(view, open_every=1)` | `c.OpenEvery = time.Second` | `.open_every(1.0)` |
| From another thread | `c.refresh()` | `c.Refresh()` | `c.refresher().now()` |

Following a command costs nothing while it is quiet, so prefer it to looking every few seconds.

## The music player

It shows and controls whatever is playing, through `playerctl`: [Python](python/music.py),
[Go](go/examples/music/main.go), [Rust](rust/examples/music.rs). All three look and act the same. Run
one of them:

    python sdk/python/music.py
    (cd sdk/go && go run ./examples/music)
    (cd sdk/rust && cargo run --release --example music)

| | Memory of its own | Program on disk |
| --- | --- | --- |
| Rust | 0.5 MB | 0.4 MB |
| Go | 4.7 MB | 2.5 MB |
| Python | 6.3 MB | Python itself |

`playerctl`, which each of them keeps running, takes about 1.5 MB more. None of them wakes up while
the section is closed and the song stays the same.

## Using a library from your own project

- **Python:** put `python/marrow.py` next to your script, or
  `pip install "git+https://github.com/aditya-gupta-dev/marrow#subdirectory=sdk/python"`
- **Go:** `go get github.com/aditya-gupta-dev/marrow/sdk/go`, and import it as `marrow`
- **Rust:** `cargo add marrow --git https://github.com/aditya-gupta-dev/marrow`
- **Anything else:** the whole conversation is lines of text; see [PROTOCOL.md](PROTOCOL.md).

To start a component with Hyprland, in its Lua config:

    hl.on("hyprland.start", function() hl.exec_cmd("python /path/to/component.py") end)

Any program you run as yourself can connect, as it could open a window. At most 16 can at once.
