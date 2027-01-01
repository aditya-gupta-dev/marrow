# How a component talks to marrow

The libraries in this folder do this for you. This is for writing one in another language.

Connect a stream socket to `$XDG_RUNTIME_DIR/marrow-components.sock`. Both sides send lines of UTF-8
that end in `\n`. The words of a line are separated by tabs; words left off at the end are empty.
A flag is `1` or `0`, a level is a whole number from 0 to 1000. Text holds no tabs or line breaks.

## To marrow

First, once: `hello 1 NAME TITLE ICON`. `NAME` is made of `a-z`, `0-9` and `-`; it is also what
`marrow NAME` opens. marrow answers `welcome 1`, or `refused WHY` and hangs up.

Then, whenever something changed, everything there is to show, between `begin` and `end`:

| Line | Shows |
| --- | --- |
| `bar ICON TEXT LEVEL ON` | What is in the bar. No `ICON` means the one from `hello`; no `LEVEL` means a flat icon. Without this line there is only the icon |
| `hide` | Nothing in the bar |
| `switch ID ON WORD` | The switch in the section's corner |
| `heading TEXT` | A small heading |
| `text TEXT` | A paragraph |
| `title TEXT MORE` | Large text, with a quiet line below it |
| `pair LEFT RIGHT` | Two short texts at either end of a line |
| `empty TEXT` | The face, and why there is nothing else |
| `row ID ICON NAME MORE ON` | A line of a list |
| `choice ID NAME ON` | One of several, of which one is on |
| `level ID ICON LEVEL MORE` | A level; with an `ID` it can be dragged |
| `button ID ICON NAME MAIN` | A button. With an icon the name is shown in the bar when pointed at. Buttons in a row stand side by side |
| `field ID ASK SECRET` | Somewhere to type |

Something with an empty `ID` is only there to be read. An `ID` should stay the same from one scene to
the next. marrow paints only what differs, so sending everything is cheap.

Icons: `speaker mic sun keyboard wifi bluetooth battery bolt bell lock headphones close wire phone
tick mouse note play pause stop next previous plus minus clock folder cloud search drop chip`.

## From marrow

| Line | When |
| --- | --- |
| `open`, `close` | The section is shown, or no longer |
| `click ID` | A button, row, choice or switch was pressed |
| `alt ID` | The same with the right button; `alt bar` is the icon in the bar |
| `set ID LEVEL` | A level was dragged. Many of these can come at once; only the last counts |
| `text ID TEXT` | Enter was pressed in a field |
| `scroll bar 1`, `scroll bar -1` | The wheel was turned up or down over the icon |
| `error WHY` | A line was not understood; the rest still counts |

marrow waits for no one: a component that does not read is cut off. At most 16 components can be
connected, with at most 200 lines in a section.
