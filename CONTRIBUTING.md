# Taking part

Bug reports, fixes, components and ideas are welcome. For anything large, open an issue first, so
that the work is not done in vain: marrow stays small on purpose, and some things are better off as a
[component](sdk/README.md) or another program.

## Building and testing

    make                   # out/marrow
    make check test        # before every commit
    tests/run              # before a pull request that changes how marrow behaves

Use the Blood version named in the [README](README.md#install); newer ones may not compile marrow yet.
`out/marrow` runs next to another shell. You will see two bars, and your desktop keeps working.

To look at a section without starting anything, the design bench paints one from made-up state:

    blood run marrow.shot.main -- wifi /tmp/wifi.ppm

[docs/architecture.md](docs/architecture.md) says where things are, and
[tests/README.md](tests/README.md) how the sandbox works.

## What to keep in mind

- **It has to stay cheap.** Nothing polls while nothing happens, nothing is painted that did not
  change, and what a section needs is let go when it closes. Say in the pull request what a change
  costs if it adds a timer, a buffer or a cache.
- **It has to look like marrow.** Crushed black, bone, and one flat red that only ever means "live".
  Colours and shapes are in `src/look.blood`; use those instead of new ones.
- **Words are plain.** Say what something is or does, without jargon or exclamation marks.
- **Comments say why**, where the code cannot. There is no formatter for Blood yet; follow the file
  you are in.
- **Never wait for a service.** Send the question and let the answer arrive as an event.
- New behaviour needs a test: a unit test next to the code, or a suite in `tests/suites`.

## Pull requests

Keep one change to one pull request, add a line to [CHANGELOG.md](CHANGELOG.md) under "Unreleased",
and include a picture if it can be seen. Your contribution is published under the [MIT License](LICENSE).

## Releasing

1. Set the version in `package.blood`, `src/main.blood`, `sdk/rust/Cargo.toml` and
   `sdk/python/pyproject.toml`, and name it in `CHANGELOG.md`. `make check` compares them.
2. Run `make check test` and `tests/run`.
3. Tag it `vX.Y.Z`, and `sdk/go/vX.Y.Z` for the Go library. The release workflow builds the program.
