package main

import (
	"fmt"
	marrow "github.com/aditya-gupta-dev/marrow/sdk/go"
	"log"
	"os"
)

func main() {
	f, _ := os.Create(os.Args[1])
	say := func(a ...any) { fmt.Fprintln(f, a...) }
	on, v, pick, n, line := true, 0.5, "A", 0, ""
	c := marrow.New("probe", "Probe", "drop")
	c.Follow("echo hey; sleep 100", func(l string) { line = l })
	log.Fatal(c.Run(func(ui *marrow.UI) {
		ui.Bar(fmt.Sprint(n)).Level(v).Alt(func() { say("baralt") }).Scroll(func(d int) { say("barscroll", d) })
		ui.Switch("Sw", on, func(b bool) { on = b; say("on", b) })
		ui.Row("Row", func() { say("row") }).More(line).Icon("drop").Alt(func() { say("rowalt") })
		for _, k := range []string{"A", "B"} {
			ui.Choice(k, pick == k, func() { pick = k; say("pick", k) })
		}
		ui.Level(v, func(x float64) { v = x; say("v", fmt.Sprintf("%.1f", x)) })
		ui.Button("One", func() { n++; say("n", n) })
		ui.Button("One", func() { say("second") })
		ui.Button("Next", func() { say("next") }).Icon("next")
		ui.Field("Say\tit", func(t string) { say("text", t) })
		if ui.Open {
			ui.Text("open")
		} else {
			ui.Text("shut")
		}
	}))
}
