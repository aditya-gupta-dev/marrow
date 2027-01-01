import sys; sys.path.insert(0,__import__("os").environ["ROOT"]+"/sdk/python"); sys.dont_write_bytecode=True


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
