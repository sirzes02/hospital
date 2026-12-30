# 0001. Godot, GDScript and GUT

- Status: Accepted
- Date: 2026-12-30

## Context

The goal is to learn how a game is made with an engine, shaders included, with free tools. Godot can be programmed in
GDScript, C# or C++. It has no test framework for games: the common addons are GUT and gdUnit4.

## Decision

We will use Godot 4.8 with typed GDScript, its shader language, and GUT for the tests. GUT is kept in the repository, so
that every clone tests with the same version. The renderer is Forward+, for the volumetric fog and the SDFGI.

## Consequences

- Most examples and documentation can be followed as they are.
- GUT 9.7.1 is published for Godot 4.7. Our tests run with 4.8; update it when there is a version for it.
- Forward+ asks for a modern GPU, and leaves out the web.
- Shaders, light and sound are checked by looking and listening, not with tests.
