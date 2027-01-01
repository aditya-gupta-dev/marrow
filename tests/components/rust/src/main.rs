use std::{fs::File, io::Write};
struct St { f: File, on: bool, v: f64, pick: &'static str, n: u32, line: String }
impl St { fn say(&mut self, s: impl std::fmt::Display) { let _ = writeln!(self.f, "{s}"); } }
fn main() -> Result<(), String> {
    let st = St { f: File::create(std::env::args().nth(1).unwrap()).unwrap(), on: true, v: 0.5, pick: "A", n: 0, line: String::new() };
    marrow::Component::new("probe", "Probe", "drop").follow("echo hey; sleep 100", |s: &mut St, l| s.line = l.into()).run(st, |s, ui| {
        ui.bar(s.n).level(s.v).alt(|s| s.say("baralt")).scroll(|s, d| s.say(format!("barscroll {d}")));
        ui.switch("Sw", s.on, |s, b| { s.on = b; s.say(format!("on {b}")) });
        ui.row("Row").click(|s| s.say("row")).more(&s.line).icon("drop").alt(|s| s.say("rowalt"));
        for k in ["A", "B"] { ui.choice(k, s.pick == k, move |s| { s.pick = k; s.say(format!("pick {k}")) }); }
        ui.level(s.v).change(|s, x| { s.v = x; s.say(format!("v {x:.1}")) });
        ui.button("One", |s| { s.n += 1; s.say(format!("n {}", s.n)) }); ui.button("One", |s| s.say("second")); ui.button("Next", |s| s.say("next")).icon("next");
        ui.field("Say\tit", |s, t| s.say(format!("text {t}")));
        ui.text(if ui.open { "open" } else { "shut" });
    })
}
