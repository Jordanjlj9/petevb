# Pete n VB — Kristal mod

A playable recreation of PootStablook's fan-made Pete n VB fight ("One Hell Of A Ride"), built in
[Kristal](https://github.com/KristalTeam/Kristal). Mod id: `petevb` — put this folder at `Kristal/mods/petevb`.

Everything below was matched frame by frame (positions, sprites, colours and timings measured
from the recordings) against three screen recordings of the video.

## Intro (overworld)

- Black screen, "Over there, lil' partner!", **Use Key / Do Not** (the heart starts in the middle)
- The door fades in, the boards/tape/chains glow white and pop off, the bandaid flutters down,
  the door opens and the screen goes black
- The set fades in empty; Pete walks in from the left, the party follows him in
- Full dialogue with the same speakers, portraits and line breaks as the video; Pete's poses follow it
- "Can't believe that you're so S T U P I D": he draws, three stars light up over his head, Susie and
  Ralsei jump, the room dims, BANG
- **Ambush**: Pete as a dark sprite with a grey edge (smoking gun), the green shell flies at Kris and grows,
  the SOUL fades in pink → white → red, Kris raises his shield, SOUL turns green with a heart burst,
  **Press [Z]**, the shell pops, the SOUL zips to the middle, three shots (light blue far away, red up
  close) to block with the shield (arrow keys, diagonals work)
- Susie swings her axe out at "What the hell?!", jumps at "IDIOTS!!!!!" and "SHUTUP!!!!!"
- Camera pans up into white, "Just smile to the camera, Lightner." … **Lights / Camera / ACTION!** with
  the party fading in as silhouettes, Susie swings her axe, and the battle fades in with its theme

## Battle

- Party HP 150 / 170 / 130
- Kris: **Check / Reason / Intervention**; Susie's S-Action and Ralsei's R-Action: **Reason**
- Turn 1 **"Lock and loaded."** green SOUL + shield, the sign shows where the next shot comes from,
  then the big green shell
- Turn 2 **"IT'S MY BOOT!"**, turn 3 **"Let's put some holes into ya!"**
- Turn 4: Susie's idea → **Empty Cylinder** QTE (+1% mercy per bullet), Ralsei learns it, Kris gets
  **Distract**. Empty Cylinder only works on a turn Kris distracted Pete.
- Turns 4–8 (distract turns): "A friend for a friend" (VB head), "Onwards my steed!" (puppet horse),
  "Let's make some noise!" (cartridges), "I'm a-givin' ya one second to draw a gun!" (quick draw)
- **Green bullets** (the big shell, the horse's green orbs) hit you if the shield isn't facing them,
  and bounce straight back if it is.
- Battle theme: `assets/music/pete_battle.ogg`, one seamless loop (130.76 s) cut from the recording.

## Art

All art is by **PootStablook / PooterStapot** (official Pete n VB sheet, background sheet and the
Fun Gang sheet), cut by script. Party sprites are Kristal's own.

## Not in yet

- Voice lines and most of the original sound effects (stand-ins from Kristal are used)
- Turn 8's attack and everything after it in the video (waiting on more recordings); after turn 8 the
  distract attacks repeat

## Testing

Run Kristal with LÖVE 11.5 and pick **Pete n VB**, or: `love . --mod petevb --auto-mod-start`.
`"dev": true` is on, so the debug console and keys work (e.g. CTRL+F ends the current attack).
