// A music player for marrow. Shows and controls whatever is playing: Spotify, a browser, mpv.
package main

import (
	"fmt"
	"log"
	"strconv"
	"strings"
	"time"

	"github.com/aditya-gupta-dev/marrow/sdk/go"
)

func control(words ...string) func() { return func() { marrow.Call("playerctl", words...) } }

func clock(s float64) string { return fmt.Sprintf("%d:%02d", int(s)/60, int(s)%60) }

func main() {
	song := make([]string, 4) // status, title, artist, length in microseconds

	music := marrow.New("music", "Music", "note")
	music.OpenEvery = time.Second
	music.Follow("playerctl metadata -F -f '{{status}}\t{{title}}\t{{artist}}\t{{mpris:length}}'", func(line string) {
		song = append(strings.Split(line, "\t"), "", "", "")
	})
	log.Fatal(music.Run(func(ui *marrow.UI) {
		if song[0] == "" || song[0] == "Stopped" {
			ui.Hide()
			ui.Empty("Nothing is playing.")
			return
		}
		name, playing := "Play", song[0] == "Playing"
		if playing {
			name = "Pause"
		}
		ui.Bar(song[1]).On(playing).Alt(control("play-pause"))
		ui.Title(song[1], song[2])
		if end, _ := strconv.ParseFloat(song[3], 64); ui.Open && end > 0 {
			end /= 1e6
			at, _ := strconv.ParseFloat(marrow.Call("playerctl", "position"), 64)
			ui.Level(at/end, func(to float64) { marrow.Call("playerctl", "position", fmt.Sprint(to*end)) })
			ui.Pair(clock(at), clock(end))
		}
		ui.Button("Previous", control("previous")).Icon("previous")
		ui.Button(name, control("play-pause")).Icon(strings.ToLower(name)).On(true)
		ui.Button("Next", control("next")).Icon("next")
	}))
}
