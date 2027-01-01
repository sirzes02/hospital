# Hospital

A first-person horror game made with Godot 4.8. The goal is to **study Godot, GDScript and shaders**. Claude prepares
each lesson, and Santi types the code and studies it. Santi knows many languages (C++, Java, Kotlin, Swift): do not
explain the basics of programming, only what is special here.

Talk to Santi in **Spanish**, informally. Code, comments, docs and commits are in **English**.

## How a lesson works

The same way as in `~/projects/Doom`:

1. **Everything inside Godot is Santi's**: scenes, nodes, scripts, shaders, materials, the Input Map, the project settings
   and the addons. Claude creates no files there, not even empty ones or repetitive ones. The chat gives small steps, with
   the names, the values and what each thing is for, and Claude makes them only in its own copy, to check the lesson.
2. **Scripts and shaders**: Santi creates them in the editor. The chat shows new files whole, with their comments, and
   only the change for the files that exist.
3. **Tests**: Santi installs GUT when a lesson gets to it. From then on Claude writes the tests whole in `test/`, the only
   exception to rule 1, and says so.
4. **Outside Godot** (`scripts/`, `.github/`, `docs/`, hooks), Claude keeps things working.
5. When Santi says **"sigamos"**: review what was typed, run `./scripts/check.sh`, and commit the lesson without asking
   (with its mark in `docs/ROADMAP.md`). Then give the next lesson.
   - If the tests fail, explain the bug and do not commit: Santi fixes the logic.
   - Claude fixes tiny slips (format, repeated comments), and says so.
   - **Commits only. Santi does the pushes.**

Order of the message: result of the review and commit, the files in order with their code, "Lo nuevo de Godot" (short
points), "Comprobar" (the expected number of tests and what is seen), what was checked, and what comes next.

Before giving a lesson, write it finished in a copy outside the project, and check it there. Every lesson needs a result
that can be seen.

Do not add exercises or questions about the lesson at the end. Installs are given as commands, never run.

## Conventions

- Typed GDScript: a declaration without a type is an error. The format is that of gdformat (tabs, 100 columns).
- Scenes, scripts and shaders live together, by part of the game: `src/player/player.tscn`, `src/player/player.gd`.
- Files and folders in snake_case; classes and nodes in PascalCase; signals in the past (`battery_ran_out`).
- Calls go down and signals go up: a node does not look for its parent.
- Keep the rules of the game apart from input and drawing, so that they can be tested.
- Comments are short and in simple English. `##` documents, `#` explains.
- Tests go in `test/unit/test_<file>.gd`.
- Conventional Commits, checked by a hook: `feat(player): walk around the room`.
- Do not rename or edit scenes while Santi has Godot open: the editor saves its old version, and gives new UIDs.
- Never edit `addons/gut`. Assets from outside go in `CREDITS.md` with their license.

## Commands

    ./scripts/check.sh     # everything CI checks: format, lint and tests
    ./scripts/format.sh
    ./scripts/test.sh

## Where we are (2027-01-01)

Phase 1 is done (lessons 1 to 4): two rooms, a corridor, doors, the player and a flashlight with its battery. The first
model, a bed, is in the rooms, and the light bounces (SDFGI). Lesson 5, a lamp that flickers with
its own shader, is done too. Lesson 6 too: the walls are old plaster with damp
stains, and the flashlight is held low so that the shadows climb the walls. Lesson 7: rust runs
down them with the time (`Decay`). Lesson 8: a
curtain next to the bed, moved by its shader. Lesson 9: `Lens`, the effects of the
camera, worse with less battery. Phase 2 is done. Lesson 10: real models, a
nightstand with a medical box, crutches, and a wheelchair in the corridor. Lesson 11: volumetric
fog, and a mist on the floor with its own fog shader. Lesson 12: sound, with steps, the hum of the lamp (made by
`scripts/make_hum.py`) and an echo in each place. Phase 3 is done. Lesson 13: a
monster, for now a capsule, walks along a route and opens the doors, which have their own physics layer. After a bake,
save `walkable.tres` from its menu in the Inspector: saving the scene does not write it. Lesson 14: its states
(patrol, listen, chase, search) are in `Mind`, without nodes. It hears the steps, and the player can sneak. Lesson 15:
its senses. `Sight` sees the player from farther with the flashlight on, doors make noise, and everybody has a physics
layer. It does not catch the player yet, and the doors have no sound. Lesson 16: its body is `Husk`, a scene inherited from
`zombie.glb`, almost black, with the animations of `moves.glb` by retargeting. The model is heavy (267,000 triangles):
make it lighter in lesson 19. Phase 4 is done. Next, lesson 17: keys, notes, the way out and decals.

Update this section when a lesson is committed.
