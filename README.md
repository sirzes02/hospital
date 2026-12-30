# Hospital

A short first-person horror game in an abandoned hospital, made with [Godot](https://godotengine.org) 4.8 to learn the
engine, GDScript and shaders. The name is provisional.

What is done and what comes next: [docs/ROADMAP.md](docs/ROADMAP.md). What the game is: [docs/DESIGN.md](docs/DESIGN.md).

## Getting started

Needs macOS with [Homebrew](https://brew.sh).

```sh
./scripts/setup.sh    # Godot, gdtoolkit, git hooks and tests
```

Then open `project.godot` with Godot.

## Controls

| Key   | What it does               |
| ----- | -------------------------- |
| WASD  | Walk                       |
| Mouse | Look                       |
| F     | Turn the flashlight on/off |
| Esc   | Free the mouse             |

They arrive with lesson 1 of the roadmap.

## Layout

| Folder       | What it holds                                                  |
| ------------ | -------------------------------------------------------------- |
| `src/`       | Scenes, scripts and shaders, one folder per part of the game   |
| `test/`      | Tests, with [GUT](https://github.com/bitwes/Gut)               |
| `addons/gut` | GUT, not our code: it arrives with the first tests             |
| `scripts/`   | Setup, format, tests and git hooks                             |
| `docs/`      | Design, roadmap and decisions ([docs/adr/](docs/adr/README.md)) |

How to work on it: [CONTRIBUTING.md](CONTRIBUTING.md).
