//! Components for the marrow shell, in its own look: an icon in the bar and a section behind it.
//!
//! ```no_run
//! use marrow::Component;
//!
//! fn main() -> Result<(), String> {
//!     Component::new("counter", "Counter", "plus").run(0, |count, ui| {
//!         ui.bar(count);
//!         ui.title(format!("Pressed {count} times"), "");
//!         ui.button("Press", |count| *count += 1);
//!     })
//! }
//! ```
//!
//! The view says everything there is to show. It runs again after every click, drag or typed line,
//! and marrow paints what differs. The first argument of `run` is the component's own state; the
//! view reads it, and handlers are given it to change. Needs nothing but the standard library.

use std::collections::HashMap;
use std::fmt::Display;
use std::io::{BufRead, BufReader, Write};
use std::os::unix::net::UnixStream;
use std::process::{Command, Stdio};
use std::sync::mpsc::{channel, RecvTimeoutError, Sender};
use std::thread;
use std::time::{Duration, Instant};

/// Runs a program, waits for it, and returns what it printed, or nothing if it failed.
pub fn call(command: &[&str]) -> String {
    let Some((name, args)) = command.split_first() else { return String::new() };
    let out = Command::new(name).args(args).stdin(Stdio::null()).stderr(Stdio::null()).output();
    out.map(|o| String::from_utf8_lossy(&o.stdout).trim().to_string()).unwrap_or_default()
}

enum Event {
    /// A line from the connection with this number; none when it ended.
    Marrow(u32, Option<String>),
    Followed(usize, String),
    Refresh,
}

type Line<S> = Box<dyn Fn(&mut S, &str)>;

/// One program's place in the shell.
pub struct Component<S> {
    hello: String,
    every: Option<Duration>,
    open_every: Option<Duration>,
    followed: Vec<(String, Line<S>)>,
    events: (Sender<Event>, std::sync::mpsc::Receiver<Event>),
}

/// Shows the view again, from any thread.
#[derive(Clone)]
pub struct Refresh(Sender<Event>);

impl Refresh {
    pub fn now(&self) {
        let _ = self.0.send(Event::Refresh);
    }
}

impl<S> Component<S> {
    /// The name is made of a-z, 0-9 and -; `marrow NAME` opens its section.
    pub fn new(name: &str, title: &str, icon: &str) -> Self {
        let hello = format!("hello\t1\t{}\t{}\t{}\n", word(name), word(title), word(icon));
        Component { hello, every: None, open_every: None, followed: Vec::new(), events: channel() }
    }

    /// Runs the view again after this many seconds, always.
    pub fn every(mut self, seconds: f64) -> Self {
        self.every = Some(Duration::from_secs_f64(seconds));
        self
    }

    /// Runs the view again after this many seconds, while the section is open.
    pub fn open_every(mut self, seconds: f64) -> Self {
        self.open_every = Some(Duration::from_secs_f64(seconds));
        self
    }

    /// Keeps a shell command running, and gives each line it prints to `line`.
    pub fn follow(mut self, command: &str, line: impl Fn(&mut S, &str) + 'static) -> Self {
        self.followed.push((command.to_string(), Box::new(line)));
        self
    }

    /// Something to show the view again with, when other threads have news.
    pub fn refresher(&self) -> Refresh {
        Refresh(self.events.0.clone())
    }

    /// Shows `view` for good, waiting for marrow when it is not running. It returns only when marrow
    /// does not take the component, for instance because it is already running.
    pub fn run(self, mut state: S, view: impl Fn(&S, &mut Ui<S>)) -> Result<(), String> {
        for (i, (command, _)) in self.followed.iter().enumerate() {
            let (command, out) = (command.clone(), self.events.0.clone());
            thread::spawn(move || follow(&command, |line| out.send(Event::Followed(i, line)).is_ok()));
        }
        let mut sock: Option<UnixStream> = None;
        let mut number = 0;
        let mut open = false;
        let mut sent = String::new();
        let mut does: HashMap<String, Does<S>> = HashMap::new();
        let mut dial_at = Instant::now();
        let mut tick_at: Option<Instant> = None;
        loop {
            let now = Instant::now();
            let mut dirty = false;
            if sock.is_none() && now >= dial_at {
                number += 1;
                sock = self.dial(number);
                dial_at = now + Duration::from_secs(2);
                (open, dirty) = (false, sock.is_some());
                sent.clear();
            }
            let gap = self.every.into_iter().chain(self.open_every.filter(|_| open)).min();
            tick_at = gap.map(|g| tick_at.map_or(now + g, |t| t.min(now + g)));
            let wake = tick_at.into_iter().chain(sock.is_none().then_some(dial_at)).min();
            let mut batch = Vec::new();
            if !dirty {
                let first = match wake {
                    Some(t) => self.events.1.recv_timeout(t.saturating_duration_since(now)),
                    None => self.events.1.recv().map_err(|_| RecvTimeoutError::Disconnected),
                };
                batch.extend(first);
                batch.extend(self.events.1.try_iter());
                if let (Some(t), Some(g)) = (tick_at, gap) {
                    if Instant::now() >= t {
                        (tick_at, dirty) = (Some(Instant::now() + g), true);
                    }
                }
            }
            let mut said: Vec<Vec<String>> = Vec::new();
            for e in batch {
                match e {
                    Event::Refresh => dirty = true,
                    Event::Followed(i, line) => {
                        self.followed[i].1(&mut state, &line);
                        dirty = true;
                    }
                    Event::Marrow(n, _) if n != number => {}
                    Event::Marrow(_, None) => (sock, open) = (None, false),
                    Event::Marrow(_, Some(line)) => {
                        let mut words: Vec<String> = line.split('\t').map(String::from).collect();
                        words.resize(words.len().max(3), String::new());
                        said.push(words);
                    }
                }
            }
            for (i, w) in said.iter().enumerate() {
                dirty = true;
                match w[0].as_str() {
                    "refused" => return Err(w[1].clone()),
                    "error" => eprintln!("marrow: {}", w[1]),
                    "open" => open = true,
                    "close" => open = false,
                    "set" if said[i + 1..].iter().any(|l| l[0] == "set" && l[1] == w[1]) => {}
                    _ => {
                        if let Some(d) = does.get(&w[1]) {
                            d.hear(&mut state, w);
                        }
                    }
                }
            }
            if !dirty {
                continue;
            }
            let Some(s) = &mut sock else { continue };
            let mut ui = Ui { open, items: Vec::new() };
            view(&state, &mut ui);
            let (scene, handlers) = ui.scene();
            does = handlers;
            if scene != sent {
                let _ = s.write_all(scene.as_bytes()); // a failure shows up where it is read from
                sent = scene;
            }
        }
    }

    fn dial(&self, number: u32) -> Option<UnixStream> {
        let dir = std::env::var("XDG_RUNTIME_DIR").unwrap_or_else(|_| "/run/user/1000".into());
        let mut sock = UnixStream::connect(format!("{dir}/marrow-components.sock")).ok()?;
        sock.write_all(self.hello.as_bytes()).ok()?;
        let (from, out) = (sock.try_clone().ok()?, self.events.0.clone());
        thread::spawn(move || {
            lines(from, |line| out.send(Event::Marrow(number, Some(line))).is_ok());
            let _ = out.send(Event::Marrow(number, None));
        });
        Some(sock)
    }
}

fn lines(from: impl std::io::Read, mut line: impl FnMut(String) -> bool) {
    for l in BufReader::new(from).split(b'\n') {
        let Ok(l) = l else { return };
        if !line(String::from_utf8_lossy(&l).into_owned()) {
            return;
        }
    }
}

fn follow(command: &str, mut line: impl FnMut(String) -> bool) {
    loop {
        // setpriv: it should not outlive this program, however this program ends.
        let child = Command::new("setpriv").args(["--pdeathsig", "TERM", "sh", "-c", command]).stdin(Stdio::null()).stdout(Stdio::piped()).spawn();
        if let Ok(mut child) = child {
            if let Some(out) = child.stdout.take() {
                lines(out, &mut line);
            }
            let _ = child.wait();
        }
        thread::sleep(Duration::from_secs(5));
    }
}

/// One scene. What is added to it is shown from top to bottom.
pub struct Ui<S> {
    /// Whether the section is on screen right now.
    pub open: bool,
    items: Vec<Item<S>>,
}

struct Does<S> {
    click: Option<Box<dyn Fn(&mut S)>>,
    alt: Option<Box<dyn Fn(&mut S)>>,
    change: Option<Box<dyn Fn(&mut S, f64)>>,
    enter: Option<Box<dyn Fn(&mut S, &str)>>,
    scroll: Option<Box<dyn Fn(&mut S, i32)>>,
}

impl<S> Does<S> {
    fn hear(&self, state: &mut S, line: &[String]) {
        match line[0].as_str() {
            "click" => self.click.iter().for_each(|f| f(state)),
            "alt" => self.alt.iter().for_each(|f| f(state)),
            "set" => self.change.iter().for_each(|f| f(state, line[2].parse().unwrap_or(0.0) / 1000.0)),
            "text" => self.enter.iter().for_each(|f| f(state, &line[2])),
            "scroll" => self.scroll.iter().for_each(|f| f(state, line[2].parse().unwrap_or(0))),
            _ => {}
        }
    }

    fn any(&self) -> bool {
        self.click.is_some() || self.alt.is_some() || self.change.is_some() || self.enter.is_some()
    }
}

/// Something in a scene. Its methods change it and return it, so they can be chained.
pub struct Item<S> {
    kind: &'static str,
    name: String,
    icon: String,
    more: String,
    value: Option<f64>,
    on: bool,
    does: Does<S>,
}

impl<S> Item<S> {
    /// An icon before it, or on it if it is a button.
    pub fn icon(&mut self, name: &str) -> &mut Self {
        self.icon = word(name);
        self
    }

    /// The quiet text at its end.
    pub fn more(&mut self, text: impl Display) -> &mut Self {
        self.more = word(text);
        self
    }

    /// Whether it is the one that is chosen, playing or connected. An `on` button stands out.
    pub fn on(&mut self, on: bool) -> &mut Self {
        self.on = on;
        self
    }

    /// Fills the icon in the bar up to `v`, from 0 to 1.
    pub fn level(&mut self, v: f64) -> &mut Self {
        self.value = Some(v);
        self
    }

    /// Hides what is typed into a field.
    pub fn secret(&mut self) -> &mut Self {
        self.on(true)
    }

    /// A click with the right button.
    pub fn alt(&mut self, f: impl Fn(&mut S) + 'static) -> &mut Self {
        self.does.alt = Some(Box::new(f));
        self
    }

    /// A click on something that is otherwise only there to be read, such as a row.
    pub fn click(&mut self, f: impl Fn(&mut S) + 'static) -> &mut Self {
        self.does.click = Some(Box::new(f));
        self
    }

    /// Lets a level be dragged; `f` is given the new one.
    pub fn change(&mut self, f: impl Fn(&mut S, f64) + 'static) -> &mut Self {
        self.does.change = Some(Box::new(f));
        self
    }

    /// The wheel over the icon in the bar: 1 is up, -1 is down.
    pub fn scroll(&mut self, f: impl Fn(&mut S, i32) + 'static) -> &mut Self {
        self.does.scroll = Some(Box::new(f));
        self
    }
}

impl<S> Ui<S> {
    fn add(&mut self, kind: &'static str, name: impl Display) -> &mut Item<S> {
        let does = Does { click: None, alt: None, change: None, enter: None, scroll: None };
        self.items.push(Item { kind, name: word(name), icon: String::new(), more: String::new(), value: None, on: false, does });
        self.items.last_mut().expect("it was just added")
    }

    /// What the bar shows next to the icon.
    pub fn bar(&mut self, text: impl Display) -> &mut Item<S> {
        self.add("bar", text)
    }

    /// Nothing in the bar for now.
    pub fn hide(&mut self) {
        self.add("hide", "");
    }

    /// The switch in the section's corner; `change` is given the new state.
    pub fn switch(&mut self, word: impl Display, on: bool, change: impl Fn(&mut S, bool) + 'static) {
        self.add("switch", word).on(on).click(move |s| change(s, !on));
    }

    /// A small heading.
    pub fn heading(&mut self, text: impl Display) {
        self.add("heading", text);
    }

    /// A paragraph.
    pub fn text(&mut self, text: impl Display) {
        self.add("text", text);
    }

    /// Large text with a quiet line below it.
    pub fn title(&mut self, text: impl Display, more: impl Display) {
        self.add("title", text).more(more);
    }

    /// Two short texts at either end of a line.
    pub fn pair(&mut self, left: impl Display, right: impl Display) {
        self.add("pair", left).more(right);
    }

    /// The face, for when there is nothing to show.
    pub fn empty(&mut self, text: impl Display) {
        self.add("empty", text);
    }

    /// A line of a list. Give it a `click` if it does something.
    pub fn row(&mut self, name: impl Display) -> &mut Item<S> {
        self.add("row", name)
    }

    /// One of several, of which one is on.
    pub fn choice(&mut self, name: impl Display, on: bool, click: impl Fn(&mut S) + 'static) -> &mut Item<S> {
        self.add("choice", name).on(on).click(click)
    }

    /// A level from 0 to 1. Give it a `change` if it can be dragged.
    pub fn level(&mut self, value: f64) -> &mut Item<S> {
        self.add("level", "").level(value)
    }

    /// A button. Buttons that follow one another stand side by side.
    pub fn button(&mut self, name: impl Display, click: impl Fn(&mut S) + 'static) -> &mut Item<S> {
        self.add("button", name).click(click)
    }

    /// Somewhere to type; `enter` is given the text.
    pub fn field(&mut self, ask: impl Display, enter: impl Fn(&mut S, &str) + 'static) -> &mut Item<S> {
        let item = self.add("field", ask);
        item.does.enter = Some(Box::new(enter));
        item
    }

    fn scene(self) -> (String, HashMap<String, Does<S>>) {
        let mut out = String::from("begin\n");
        let mut does = HashMap::new();
        for i in self.items {
            let Item { kind, name, icon, more, value, on, does: d } = i;
            let on = on as u8;
            let level = value.map(thousand).unwrap_or_default();
            let id = if kind == "bar" { "bar".to_string() } else if d.any() { unused(&does, kind, if kind == "switch" { "" } else { &name }) } else { String::new() };
            match kind {
                "bar" => out += &format!("bar\t{icon}\t{name}\t{level}\t{on}\n"),
                "hide" => out += "hide\n",
                "title" | "pair" => out += &format!("{kind}\t{name}\t{more}\n"),
                "switch" => out += &format!("switch\t{id}\t{on}\t{name}\n"),
                "row" => out += &format!("row\t{id}\t{icon}\t{name}\t{more}\t{on}\n"),
                "level" => out += &format!("level\t{id}\t{icon}\t{level}\t{more}\n"),
                "button" => out += &format!("button\t{id}\t{icon}\t{name}\t{on}\n"),
                "choice" | "field" => out += &format!("{kind}\t{id}\t{name}\t{on}\n"),
                _ => out += &format!("{kind}\t{name}\n"),
            }
            if !id.is_empty() {
                does.insert(id, d);
            }
        }
        out += "end\n";
        (out, does)
    }
}

/// Names an item the same way in every scene.
fn unused<S>(taken: &HashMap<String, Does<S>>, kind: &str, name: &str) -> String {
    let base = format!("{kind}:{name}");
    let mut id = base.clone();
    let mut n = 1;
    while taken.contains_key(&id) {
        n += 1;
        id = format!("{base}#{n}");
    }
    id
}

fn word(s: impl Display) -> String {
    s.to_string().chars().map(|c| if c < ' ' { ' ' } else { c }).collect()
}

fn thousand(v: f64) -> String {
    ((v.clamp(0.0, 1.0) * 1000.0).round() as u32).to_string()
}
