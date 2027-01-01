import sys; sys.path.insert(0, __import__("os").environ["ROOT"] + "/sdk/python"); sys.dont_write_bytecode = True
from marrow import Component
log = open(sys.argv[1], "w", buffering=1); st = {"on": True, "v": 0.5, "pick": "A", "n": 0, "line": ""}
def say(*a): log.write(" ".join(map(str, a)) + "\n")
def put(k, v): st[k] = v; say(k, f"{v:.1f}" if k == "v" else v)
def view(ui):
    ui.bar(st["n"], alt=lambda: say("baralt"), scroll=lambda d: say("barscroll", d), level=st["v"])
    ui.switch("Sw", st["on"], lambda on: put("on", str(on).lower()) or st.update(on=on))
    ui.row("Row", lambda: say("row"), more=st["line"], icon="drop", alt=lambda: say("rowalt"))
    ui.choice("A", st["pick"] == "A", lambda: put("pick", "A")); ui.choice("B", st["pick"] == "B", lambda: put("pick", "B"))
    ui.level(st["v"], lambda v: put("v", v))
    ui.button("One", lambda: put("n", st["n"] + 1)); ui.button("One", lambda: say("second")); ui.button("Next", lambda: say("next"), icon="next")
    ui.field("Say\tit", lambda t: say("text", t)); ui.text("open" if ui.open else "shut")
c = Component("probe", "Probe", icon="drop"); c.follow("echo hey; sleep 100", lambda l: st.update(line=l)); c.run(view)
