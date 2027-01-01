//! A music player for marrow. Shows and controls whatever is playing: Spotify, a browser, mpv.
use marrow::{call, Component};

fn clock(s: f64) -> String {
    format!("{}:{:02}", s as u32 / 60, s as u32 % 60)
}

fn main() -> Result<(), String> {
    Component::new("music", "Music", "note")
        .open_every(1.0)
        .follow("playerctl metadata -F -f '{{status}}\t{{title}}\t{{artist}}\t{{mpris:length}}'", |song: &mut String, line| *song = line.into())
        .run(String::new(), |song, ui| {
            let mut of = song.split('\t');
            let mut next = || of.next().unwrap_or("");
            let (status, title, artist, length) = (next(), next(), next(), next());
            if status.is_empty() || status == "Stopped" {
                ui.hide();
                return ui.empty("Nothing is playing.");
            }
            let playing = status == "Playing";
            let (name, icon) = if playing { ("Pause", "pause") } else { ("Play", "play") };
            ui.bar(title).on(playing).alt(|_| drop(call(&["playerctl", "play-pause"])));
            ui.title(title, artist);
            if let (true, Ok(end)) = (ui.open, length.parse::<f64>()) {
                let end = end / 1e6;
                let at = call(&["playerctl", "position"]).parse().unwrap_or(0.0);
                ui.level(at / end).change(move |_, to| drop(call(&["playerctl", "position", &(to * end).to_string()])));
                ui.pair(clock(at), clock(end));
            }
            ui.button("Previous", |_| drop(call(&["playerctl", "previous"]))).icon("previous");
            ui.button(name, |_| drop(call(&["playerctl", "play-pause"]))).icon(icon).on(true);
            ui.button("Next", |_| drop(call(&["playerctl", "next"]))).icon("next");
        })
}
