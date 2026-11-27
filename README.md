# Pete n VB — Kristal mod

A playable recreation of PootStablook's fan-made Pete n VB fight ("One Hell Of A Ride"), built in
[Kristal](https://github.com/KristalTeam/Kristal). Mod id: `petevb` — put this folder at `Kristal/mods/petevb`.

Everything below was matched frame by frame against two screen recordings of the video
(intro 0:00–2:56 and the fight up to ~6:16).

## Intro (overworld)

- Black screen, "Over there, lil' partner!", **Use Key / Do Not**
- The door fades in, the boards/tape/chains flash white and fly off, the bandaid drops, the door opens and we go through
- The set starts dark and empty, then the lights come on
- Full dialogue with the same speakers, portraits and line breaks as the video; Pete's poses follow it
  (back turned → turning round → drawing his gun → crouched → aiming on "Left me no choice", "IDIOTS!!!!!", "SHUTUP!!!!!")
- **Ambush**: hard cut to black, white-outline Pete twirling his gun, big green bullet stops at Kris,
  SOUL goes red → white flash → green with a burst, **Press [Z]**, Kris's shield, bullet shatters,
  SOUL zips to the middle, three shots to block with the shield (arrow keys, diagonals work)
- Camera pans up into white: "Just smile to the camera, Lightner." … then **Lights / Camera / ACTION!**

## Battle

- Party HP 150 / 170 / 130, Susie has Rude Buster + UltimatHeal, Ralsei Heal Prayer + Pacify (chapter 2 setup)
- Opens on Pete's set → silhouettes on white → "Bullseye!" reel → the desert set
- Kris: **Check / Reason / Intervention**; Susie's S-Action and Ralsei's R-Action: **Reason**
- Turn 1: Ralsei and Pete's bubbles → **"Lock and loaded."** green SOUL + shield, sign shows where the next shot comes from, big green bullet at the end
- Turn 2: Susie / Pete / Ralsei argument → **"IT'S MY BOOT!"** boot on a chain, pellets, the white creature climbing out
- Turn 3: Ralsei pleads, Pete reloads (CLICK!) → **"Let's put some holes into ya!"** riders + crosshair
- Turn 4: Susie's idea → **Empty Cylinder** QTE (press Z when the circle meets the ring; +1% mercy per bullet),
  Ralsei learns it, Kris gets **Distract**. Empty Cylinder only works on a turn Kris distracted Pete.

## Art

All art is by **PootStablook / PooterStapot** (official Pete n VB sheet + background sheet), cut by script.
Still placeholder: Kris's pink shield and the shield bar graphics in `assets/sprites/ambush/`.

## TODO

- Fight music and sound effects (the recordings were checked frame by frame, so no audio was matched)
- "Do Not" at the door, and the cut-off lines ("I'm pretty good at di…")
- The Check text
- Everything after ~6:16 of the video: the rhythm section (~4:57 in the full video), the grand finale (~11:13),
  the ending and the Shadow Crystal (~14:13). Turns after turn 4 currently loop the three attacks.

## Testing

Run Kristal with LÖVE 11.5 and pick **Pete n VB**, or: `love . --mod petevb --auto-mod-start`.
`"dev": true` is on, so the debug console and keys work (e.g. CTRL+F ends the current attack).
