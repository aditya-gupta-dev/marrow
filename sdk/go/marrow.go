// Package marrow makes components for the marrow shell, in its own look: an icon in the bar and a
// section behind it.
//
//	count := 0
//	c := marrow.New("counter", "Counter", "plus")
//	log.Fatal(c.Run(func(ui *marrow.UI) {
//		ui.Bar(fmt.Sprint(count))
//		ui.Title(fmt.Sprintf("Pressed %d times", count), "")
//		ui.Button("Press", func() { count++ })
//	}))
//
// The view says everything there is to show. It runs again after every click, drag or typed line,
// and marrow paints what differs. Views and handlers never run at the same time, so they need no
// locks between them.
package marrow

import (
	"bufio"
	"errors"
	"fmt"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strconv"
	"strings"
	"time"
)

// Call runs a program, waits for it, and returns what it printed, or "" if it failed.
func Call(name string, args ...string) string {
	out, _ := exec.Command(name, args...).Output()
	return strings.TrimSpace(string(out))
}

// Component is one program's place in the shell.
type Component struct {
	// Every and OpenEvery run the view again after that long: always, or only while the section is
	// open. Zero is never.
	Every, OpenEvery time.Duration

	hello  string
	events chan event
	woken  chan struct{}
}

type event struct {
	conn net.Conn // whom it came from, if it came from marrow
	gone bool
	line []string
	do   func()
}

// New describes a component. The name is made of a-z, 0-9 and -; `marrow NAME` opens its section.
func New(name, title, icon string) *Component {
	return &Component{
		hello:  strings.Join([]string{"hello", "1", word(name), word(title), word(icon)}, "\t") + "\n",
		events: make(chan event, 256),
		woken:  make(chan struct{}, 1),
	}
}

// Refresh shows the view again. It may be called from any goroutine.
func (c *Component) Refresh() {
	select {
	case c.woken <- struct{}{}:
	default:
	}
}

// Follow keeps a shell command running, and gives each line it prints to line.
func (c *Component) Follow(command string, line func(string)) {
	go func() {
		// The child is told to end when the thread that started it does, so this one stays.
		runtime.LockOSThread()
		for {
			cmd := exec.Command("setpriv", "--pdeathsig", "TERM", "sh", "-c", command)
			if out, err := cmd.StdoutPipe(); err == nil && cmd.Start() == nil {
				r := bufio.NewReader(out)
				for {
					s, err := r.ReadString('\n')
					if err != nil {
						break
					}
					c.events <- event{do: func() { line(strings.TrimSuffix(s, "\n")) }}
				}
				cmd.Wait()
			}
			time.Sleep(5 * time.Second)
		}
	}()
}

// Run shows view for good, waiting for marrow when it is not running. It returns only when marrow
// does not take the component, for instance because it is already running.
func (c *Component) Run(view func(*UI)) error {
	var (
		conn  net.Conn
		ui    *UI
		sent  string
		open  bool
		tick  = time.NewTimer(time.Hour)
		dial  = time.NewTimer(0)
		ticks time.Duration
	)
	for {
		if gap := shortest(c.Every, c.OpenEvery, open); gap != ticks {
			ticks = gap
			tick.Stop()
			if gap > 0 {
				tick.Reset(gap)
			}
		}
		var batch []event
		select {
		case <-dial.C:
			if conn = c.dial(); conn == nil {
				dial.Reset(2 * time.Second)
				continue
			}
			sent, open = "", false
		case <-tick.C:
			if ticks > 0 {
				tick.Reset(ticks)
			}
		case <-c.woken:
		case e := <-c.events:
			batch = append(batch, e)
			for n := len(c.events); n > 0; n-- {
				batch = append(batch, <-c.events)
			}
		}
		last := map[string]int{}
		for i, e := range batch {
			if len(e.line) > 0 && e.line[0] == "set" {
				last[e.line[1]] = i
			}
		}
		for i, e := range batch {
			switch {
			case e.do != nil:
				e.do()
			case e.conn != conn:
			case e.gone:
				conn.Close()
				conn, ui, open = nil, nil, false
				dial.Reset(2 * time.Second)
			case e.line[0] == "refused":
				return errors.New(e.line[1])
			case e.line[0] == "error":
				fmt.Fprintln(os.Stderr, "marrow:", e.line[1])
			case e.line[0] == "open", e.line[0] == "close":
				open = e.line[0] == "open"
			case e.line[0] == "set" && last[e.line[1]] != i:
			case ui != nil:
				ui.hear(e.line)
			}
		}
		if conn == nil {
			continue
		}
		ui = &UI{Open: open, does: map[string]*Item{}}
		view(ui)
		if s := ui.scene(); s != sent {
			sent = s
			conn.Write([]byte(s)) // a failure shows up where it is read from
		}
	}
}

func shortest(every, openEvery time.Duration, open bool) time.Duration {
	if open && openEvery > 0 && (every == 0 || openEvery < every) {
		return openEvery
	}
	return every
}

func (c *Component) dial() net.Conn {
	dir := os.Getenv("XDG_RUNTIME_DIR")
	if dir == "" {
		dir = fmt.Sprintf("/run/user/%d", os.Getuid())
	}
	conn, err := net.Dial("unix", filepath.Join(dir, "marrow-components.sock"))
	if err != nil {
		return nil
	}
	conn.Write([]byte(c.hello))
	go func() {
		r := bufio.NewReader(conn)
		for {
			s, err := r.ReadString('\n')
			if err != nil {
				c.events <- event{conn: conn, gone: true}
				return
			}
			c.events <- event{conn: conn, line: append(strings.Split(strings.TrimSuffix(s, "\n"), "\t"), "", "")}
		}
	}()
	return conn
}

// UI is one scene. What is added to it is shown from top to bottom.
type UI struct {
	// Open says whether the section is on screen right now.
	Open bool

	items []*Item
	does  map[string]*Item
}

// Item is something in a scene. Its methods change it and return it, so they can be chained.
type Item struct {
	kind, name, icon, more string
	value                  float64
	level, on              bool

	click  func()
	alt    func()
	change func(float64)
	enter  func(string)
	scroll func(int)
}

// Icon puts an icon before it, or on it if it is a button.
func (i *Item) Icon(name string) *Item { i.icon = name; return i }

// More is the quiet text at its end.
func (i *Item) More(text string) *Item { i.more = text; return i }

// On marks it as the one that is chosen, playing or connected. An On button stands out.
func (i *Item) On(on bool) *Item { i.on = on; return i }

// Level fills the icon in the bar up to v, from 0 to 1.
func (i *Item) Level(v float64) *Item { i.value, i.level = v, true; return i }

// Secret hides what is typed into a field.
func (i *Item) Secret() *Item { i.on = true; return i }

// Alt is a click with the right button.
func (i *Item) Alt(f func()) *Item { i.alt = f; return i }

// Scroll is the wheel over the icon in the bar: 1 is up, -1 is down.
func (i *Item) Scroll(f func(int)) *Item { i.scroll = f; return i }

func (u *UI) add(i *Item) *Item { u.items = append(u.items, i); return i }

// Bar is what the bar shows next to the icon.
func (u *UI) Bar(text string) *Item { return u.add(&Item{kind: "bar", name: text}) }

// Hide leaves nothing in the bar for now.
func (u *UI) Hide() { u.add(&Item{kind: "hide"}) }

// Switch is the switch in the section's corner; change is given the new state.
func (u *UI) Switch(word string, on bool, change func(bool)) *Item {
	return u.add(&Item{kind: "switch", name: word, on: on, click: func() { change(!on) }})
}

// Heading is a small heading.
func (u *UI) Heading(text string) *Item { return u.add(&Item{kind: "heading", name: text}) }

// Text is a paragraph.
func (u *UI) Text(text string) *Item { return u.add(&Item{kind: "text", name: text}) }

// Title is large text with a quiet line below it.
func (u *UI) Title(text, more string) *Item {
	return u.add(&Item{kind: "title", name: text, more: more})
}

// Pair is two short texts at either end of a line.
func (u *UI) Pair(left, right string) *Item {
	return u.add(&Item{kind: "pair", name: left, more: right})
}

// Empty is the face, for when there is nothing to show.
func (u *UI) Empty(text string) *Item { return u.add(&Item{kind: "empty", name: text}) }

// Row is a line of a list. Without a click it is only there to be read.
func (u *UI) Row(name string, click func()) *Item {
	return u.add(&Item{kind: "row", name: name, click: click})
}

// Choice is one of several, of which one is on.
func (u *UI) Choice(name string, on bool, click func()) *Item {
	return u.add(&Item{kind: "choice", name: name, on: on, click: click})
}

// Level goes from 0 to 1. With a change it can be dragged, and change is given the new one.
func (u *UI) Level(v float64, change func(float64)) *Item {
	return u.add(&Item{kind: "level", value: v, change: change})
}

// Button is a button. Buttons that follow one another stand side by side.
func (u *UI) Button(name string, click func()) *Item {
	return u.add(&Item{kind: "button", name: name, click: click})
}

// Field is somewhere to type; enter is given the text.
func (u *UI) Field(ask string, enter func(string)) *Item {
	return u.add(&Item{kind: "field", name: ask, enter: enter})
}

func (u *UI) scene() string {
	var b strings.Builder
	line := func(words ...string) { b.WriteString(strings.Join(words, "\t") + "\n") }
	line("begin")
	for _, i := range u.items {
		id, name, more, icon := u.id(i), word(i.name), word(i.more), word(i.icon)
		switch i.kind {
		case "bar":
			level := ""
			if i.level {
				level = thousand(i.value)
			}
			line("bar", icon, name, level, flag(i.on))
		case "hide":
			line("hide")
		case "heading", "text", "empty":
			line(i.kind, name)
		case "title", "pair":
			line(i.kind, name, more)
		case "switch":
			line("switch", id, flag(i.on), name)
		case "row":
			line("row", id, icon, name, more, flag(i.on))
		case "choice":
			line("choice", id, name, flag(i.on))
		case "level":
			line("level", id, icon, thousand(i.value), more)
		case "button":
			line("button", id, icon, name, flag(i.on))
		case "field":
			line("field", id, name, flag(i.on))
		}
	}
	line("end")
	return b.String()
}

// id names an item the same way in every scene, and "" when nothing can be done with it.
func (u *UI) id(i *Item) string {
	if i.kind == "bar" {
		u.does["bar"] = i
		return ""
	}
	if i.click == nil && i.alt == nil && i.change == nil && i.enter == nil {
		return ""
	}
	base := i.kind + ":"
	if i.kind != "switch" {
		base += word(i.name)
	}
	id := base
	for n := 2; u.does[id] != nil; n++ {
		id = fmt.Sprintf("%s#%d", base, n)
	}
	u.does[id] = i
	return id
}

func (u *UI) hear(line []string) {
	i := u.does[line[1]]
	if i == nil {
		return
	}
	n, _ := strconv.Atoi(line[2])
	switch {
	case line[0] == "click" && i.click != nil:
		i.click()
	case line[0] == "alt" && i.alt != nil:
		i.alt()
	case line[0] == "set" && i.change != nil:
		i.change(float64(n) / 1000)
	case line[0] == "text" && i.enter != nil:
		i.enter(line[2])
	case line[0] == "scroll" && i.scroll != nil:
		i.scroll(n)
	}
}

func word(s string) string {
	return strings.ToValidUTF8(strings.Map(func(r rune) rune {
		if r < ' ' {
			return ' '
		}
		return r
	}, s), "")
}

func flag(on bool) string {
	if on {
		return "1"
	}
	return "0"
}

func thousand(v float64) string {
	if !(v > 0) { // also what is not a number
		return "0"
	}
	return strconv.Itoa(int(min(v, 1)*1000 + 0.5))
}
