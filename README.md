# Homebrew tap for Lectern

[Lectern](https://github.com/osandum/lectern) is a read-only Markdown
viewer: open a `.md` file and read, search, zoom or print it.

```sh
brew install osandum/lectern/lectern
lectern README.md
```

It runs on Homebrew's GTK4 and libadwaita, which the formula pulls in.
macOS support is new: see
[osandum/lectern#45](https://github.com/osandum/lectern/issues/45) for
what's been tested and what hasn't. There is no `.app` yet, so Finder
can't open Markdown files with it; run it from the terminal.

## Releasing

Point `url` at the new tag's tarball and update `sha256`:

```sh
curl -sL https://github.com/osandum/lectern/archive/refs/tags/vX.Y.Z.tar.gz | shasum -a 256
```

The formula names `python@3.15` because that's what Homebrew's
`pygobject3` is built for. When `pygobject3` moves to a newer Python,
change it here too, or the venv won't see PyGObject.
