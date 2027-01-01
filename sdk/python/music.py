"""A music player for marrow. Shows and controls whatever is playing: Spotify, a browser, mpv."""
from marrow import Component, call

song = ""  # status, title, artist and length in microseconds, with tabs between


def changed(line):
    global song
    song = line


def clock(s):
    return f"{int(s) // 60}:{int(s) % 60:02}"


def view(ui):
    status, title, artist, length = (song + "\t\t\t").split("\t")[:4]
    playing = status == "Playing"
    if not status or status == "Stopped":
        ui.hide()
        return ui.empty("Nothing is playing.")
    ui.bar(title, on=playing, alt=lambda: call("playerctl", "play-pause"))
    ui.title(title, artist)
    if ui.open and length:
        end, at = int(length) / 1e6, float(call("playerctl", "position") or 0)
        ui.level(at / end, lambda to: call("playerctl", "position", to * end))
        ui.pair(clock(at), clock(end))
    ui.button("Previous", lambda: call("playerctl", "previous"), icon="previous")
    ui.button("Pause" if playing else "Play", lambda: call("playerctl", "play-pause"), icon="pause" if playing else "play", on=True)
    ui.button("Next", lambda: call("playerctl", "next"), icon="next")


music = Component("music", "Music", icon="note")
music.follow("playerctl metadata -F -f '{{status}}\t{{title}}\t{{artist}}\t{{mpris:length}}'", changed)
music.run(view, open_every=1)
