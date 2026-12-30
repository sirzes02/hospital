# Roadmap

The lessons in order, with what each one teaches. Every lesson ends with something that can be seen in the game.
Mark one when its code and tests are done. The order may change when we reach them.

## Phase 1: walking in the dark — nodes and GDScript

At the end: a gray room to walk through with a flashlight.

- [x] 1. Room, player and flashlight: scenes, nodes, CSG, Input Map, `CharacterBody3D`, `SpotLight3D`, GUT and the first tests
- [x] 2. Battery on the screen: signals, `Control` nodes, resources
- [x] 3. Doors: `RayCast3D`, `Area3D`, tweens, an interface to interact
- [x] 4. Corridor and rooms: scenes inside scenes, instances, shared resources

## Phase 2: the first shaders

At the end: the gray room is no longer gray.

- [x] 5. A light that flickers: `fragment`, `TIME`, `uniform`, noise
- [ ] 6. A wet wall: PBR, normal and roughness maps, mixing textures
- [ ] 7. Dirt that appears: UV, world coordinates, masks
- [ ] 8. A curtain that moves: `vertex`, normals
- [ ] 9. The camera: screen texture, grain, vignette, distortion

## Phase 3: a room with final quality

At the end: one room that looks like the finished game.

- [ ] 10. Models and textures: import of glTF, scale, materials, collisions, credits
- [ ] 11. Light: shadows, volumetric fog, SDFGI, exposure, decals
- [ ] 12. Sound: 3D audio, buses, reverb, steps for each floor

## Phase 4: the monster

At the end: something that looks for you.

- [ ] 13. Walking alone: `NavigationRegion3D`, `NavigationAgent3D`
- [ ] 14. States: patrol, listen, chase, search
- [ ] 15. Senses: field of view, noise, light, collision layers
- [ ] 16. Animation: `AnimationTree`, blending, retargeting

## Phase 5: a finished game

At the end: something to send to a friend.

- [ ] 17. Keys, notes and the way out
- [ ] 18. Menus, options and saved games
- [ ] 19. Measuring and making it faster: the profiler, occlusion, LOD
- [ ] 20. Exporting for macOS, Windows and Linux
