# make            build out/marrow for this machine
# make check      types, ownership, version numbers
# make test       unit tests
# make sandbox    the whole shell, in a compositor of its own (see tests/README.md)
# make install    into PREFIX, /usr/local by default; DESTDIR works as usual
PREFIX ?= /usr/local
BLOOD ?= blood
# "generic" makes a program that runs on any x86-64 machine
BLOOD_CPU ?= native
export BLOOD_CPU

VERSION := $(shell sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
SOURCES := package.blood package.lock $(wildcard src/*.blood)

all: out/marrow

# Small before fast: nothing here is busy for long.
out/marrow: $(SOURCES)
	@mkdir -p out
	$(BLOOD) build --release --opt s --lto full -o $@

check:
	$(BLOOD) check
	@for f in src/main.blood sdk/rust/Cargo.toml sdk/python/pyproject.toml; do \
		grep -q '"$(VERSION)"' $$f || { echo "$$f does not say version $(VERSION)"; exit 1; }; done
	@grep -q '^## \[$(VERSION)\]' CHANGELOG.md || { echo "CHANGELOG.md has nothing about $(VERSION)"; exit 1; }

test:
	$(BLOOD) test

sandbox: out/marrow
	tests/run

install: out/marrow
	install -Dm755 out/marrow $(DESTDIR)$(PREFIX)/bin/marrow
	install -Dm755 switch.sh $(DESTDIR)$(PREFIX)/bin/marrow-switch
	install -Dm644 extras/hyprland-keys.lua $(DESTDIR)$(PREFIX)/share/marrow/hyprland-keys.lua
	install -Dm644 extras/marrow.conf $(DESTDIR)$(PREFIX)/share/marrow/marrow.conf
	install -Dm644 -t $(DESTDIR)$(PREFIX)/share/licenses/marrow LICENSE licenses/*.txt

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/marrow $(DESTDIR)$(PREFIX)/bin/marrow-switch
	rm -rf $(DESTDIR)$(PREFIX)/share/marrow $(DESTDIR)$(PREFIX)/share/licenses/marrow

clean:
	rm -rf out tests/out

.PHONY: all check test sandbox install uninstall clean
