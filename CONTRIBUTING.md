# Contributing

The coding rules are in [CLAUDE.md](CLAUDE.md) (they apply to people too) and the decisions in
[docs/adr/](docs/adr/README.md).

## Commands

```sh
./scripts/format.sh                             # format and lint
./scripts/test.sh                               # all the tests
./scripts/test.sh -gselect=test_flashlight      # one file
./scripts/check.sh                              # everything CI checks
```

The tests also run inside the editor, in the GUT panel.

## Commits

The commit-msg hook checks the Conventional Commits format, `type(scope): short description`, with the types `feat`,
`fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` and `revert`. For example:
`feat(player): turn the flashlight on and off`. The pre-commit hook formats and checks the GDScript files.

## Assets

Every model, texture or sound from outside goes in `CREDITS.md` with its author, source and license, in the same commit.
