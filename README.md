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

Background, door, lock/chains, boards, tape, bandaid, reel, cactus, tumbleweed and flags are cut from the
sprite sheets by **PootStablook / PooterStapot**.

Still placeholder (need the original PNG sheet, not a JPG screenshot):
- `assets/sprites/npcs/pete/` — overworld Pete (`idle`, `turn`, `aim`)
- `assets/sprites/enemies/pete_vb/` — battle Pete
- `assets/sprites/ambush/` — Pete outline, shield bar, Kris's shield
- `assets/sprites/bullets/` — green bullet, Pete's bullets

Swap in real art with the same file names and the code picks it up.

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
