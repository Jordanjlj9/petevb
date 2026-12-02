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
- Turn 8 **"Tighten your boots"** (the giant boot stomps while Pete tap dances on the right:
  stands up, kicks the box, lunges with his leg out on every stomp, zips back), turn 9
  **"Ready. Aim. FIRE!"**
- **THE GRAND FINALE** starts on the first enemy turn once his MERCY reaches 90% (MERCY can't go
  past 99% before it): he lassos Kris's SOUL (throw, twister spin, lasso held up), flings it up off
  the screen, ink splats, the spotlit stage with cowboy Susie and Ralsei, then Pete's giant head:
  FRIEND INSIDE ME pours out of his mouth and rains down, five sticks of dynamite fly out of his head
  and tumble down onto your row (green ones just bounce off you), green goo splats onto his face and
  drips off — **catch the goo** on the hat SOUL (left/right) to fling it back into his face.
  Three hits (SLAM! / POW! / KA-BLAM!, the revolvers fire and spit out shells), his head goes dark,
  a giant bandaged bullet comes down tip first and splats into white.
- After the finale: "ENOUGH!!", the lasso drops over the party and he yanks them over, "That attack
  was nothing! I have one more in me!", he fires... a little BANG! flag. "I don't. I'm fresh out of
  ideas...", he drops it and falls flat. Back on the set Susie cuts the party free, Pete's speech,
  CartoonVoicebox + ShadowCrystal, Susie's goodbye on a black screen, then the full credits from
  the credits recording: logo, music credits, "Animation by", special thanks, the camera pulling
  back from the poster of Pete to the room, "The End", the blue SOUL in the theatre, "The End?"
  and the bird backstage ("Thank you for watching!"). The credits have their own music, cut from
  that recording; the room picture is rebuilt pixel for pixel, the theatre and bird shots are
  frames from it.
  Ending song: "That's All Folks" by Cyndi
- Pete reacts to what you did each turn (spells, FIGHT, items, SPARE, DEFEND, Check, Intervention);
  his "you emptied my cylinder" lines only play on turns you actually emptied it.
- Speech bubbles drawn like the fan game's (white box, black outline, same size every time).
- **[Z] bursts a bullet** - only the bullet-shaped ones (shells, cartridges, the big green shell;
  not the round spit or orbs), and only once it's right on top of the SOUL, past the shield.
- **Green bullets**: blocked with the shield they slow down and push through to the SOUL (that's
  the moment to press [Z]); let a green bullet hit the SOUL itself and it bounces
  straight back (the big shell, the horse's orbs, the green cartridges, the green HAW!, the
  quick-draw shell and the finale's green cartridge, which flies back into Pete's face).
- Attacks don't vanish when they hit you (the boot, the horse, the shots...).
- Quick draw ("I'm a-givin' ya one second to draw a gun!"): the DRAW! sign, towers of cut-out
  cowboys, white shots to dodge and a green shell to let hit you; Kris's HP icon gets the cowboy hat.
- The background goes dark only on Pete's last line before each attack, and the party fades out
  during attacks, like the video.
- Battle theme: `assets/music/pete_battle.ogg`, one seamless loop (130.76 s): the ogg file supplied with the recordings.

## Art

All art is by **PootStablook / PooterStapot** (official Pete n VB sheet, background sheet and the
Fun Gang sheet), cut by script. Party sprites are Kristal's own.

## Not in yet

- Voice lines and most of the original sound effects (stand-ins from Kristal are used)
- The "deltarune" logo in the credits is plain text (the real logo isn't in the sheets)

## Testing

Run Kristal with LÖVE 11.5 and pick **Pete n VB**, or: `love . --mod petevb --auto-mod-start`.
`"dev": true` is on, so the debug console and keys work (e.g. CTRL+F ends the current attack).

### Sounds and music
- DELTARUNE's own sound effects come with Kristal; a few more that the fan animation uses
  (`won` on the cylinder's +%, `battleenter` when the dynamite flies) are taken from a public
  dump of DELTARUNE's sound files, matched against the recordings by cross-correlation.
- The fight's own music and stings aren't published anywhere I could find, so they're cut cleanly
  out of the recordings: the battle theme, the showdown sting in the quick draw, the chord under
  Pete's last line before the finale, the steam, the lasso, the drum roll and shot of his last
  stand, the BANG! flag, and the ending song.
- The Grand Finale's stage plays the instrumental battle theme from the top (that's what's under
  the recording there). The recording's vocal version and its sung captions are a cover of a
  copyrighted song, so they aren't reproduced: the captions are Pete's own announcer lines
  instead, and the head fight's reveal uses DELTARUNE's own sounds.
- The battle theme cuts out where the recordings do: on the quick draw's black screen (it comes
  back on his last shot), on Pete's rage stomp before the finale (it restarts with the stage, cuts
  out as the head looms in and comes back for the head fight) and when he shouts ENOUGH!!
- The sky only drifts on your turn: it stops dead when the background darkens for Pete's attack
  line and through the whole attack (and while the cylinder is up), like the recordings.
