# Pete n VB — Kristal mod

A playable version of the fan-made Pete n VB boss fight, built in [Kristal](https://github.com/KristalTeam/Kristal).

Mod id: `petevb`. Put this folder at `Kristal/mods/petevb`.

## What's in so far

- **Intro cutscene** (`scripts/world/cutscenes/pete_intro.lua`), transcribed from the reference video 0:00–2:56:
  - Pitch black, "Over there, lil' partner!…", the locked door, **Use Key / Do Not** choice
  - Locks, tape and boards glow and fall off, door opens, zoom in
  - Pete's set, the full dialogue with Susie and Ralsei
  - **Ambush**: Pete shoots, Kris's SOUL turns green, *Press [Z]* to raise the shield, then a short green-SOUL shield section (arrow keys turn the shield)
  - The "IDIOTS!!!!!" / "SHUTUP!!!!!" rant, white-out, "Just smile to the camera, Lightner", into the battle
- **Battle** (`scripts/battle/…`): encounter opens with "* Bullseye!". Enemy, ACTs and waves are **placeholders** until the rest of the fight is recorded.

## Art

All art is by **PootStablook / PooterStapot**, cut from their official Pete n VB sheet and background sheet:
- Pete overworld (`assets/sprites/npcs/pete`): 4-direction walk, back idle, turn, draw-and-shoot, crouch, talk, aim
- Pete battle (`assets/sprites/enemies/pete_vb`), green bullet + shatter, red/blue/yellow bullets
- White-outline Pete for the ambush (generated from the shoot frames)
- Set background, door opening, lock/chains, boards, tape, bandaid, reel, cactus, tumbleweed, flags

Still placeholder: the blue shield bar and Kris's pink shield in the ambush (`assets/sprites/ambush/`).

## TODO (from the video)

- "Do Not" choice at the door (not shown in the recording)
- Ralsei's cut-off line "I'm really so…"
- Fight music
- Everything after 2:56: the reel/"Bullseye" opening, real attack patterns, rhythm section (~4:57),
  distraction mechanic (~5:48–6:00), grand finale (~11:13), ending and Shadow Crystal (~14:13)

## Testing

Run Kristal with LÖVE 11.5 and pick **Pete n VB** from the menu, or start it directly:

```
love . --mod petevb --auto-mod-start
```

The mod has `"dev": true`, so the debug console and keys are on.
