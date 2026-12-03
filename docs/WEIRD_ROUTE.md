# Weird route ("Friends Till The End") — build plan

Reference: the user's video `..._Jt8m7dC0i8I_..._Friends-Till-The-End-Fanmade_001_1080p.mp4`
(27:53, 24 fps, same crop as the normal one: `crop=1440:1080:240:0`, 1 native px = 4.5 video px).
Times below are video seconds. Everything is rebuilt from the video like the normal route:
sprites/backgrounds cut from it, sounds/music from its audio (user-supplied), lines typed as shown.
No new art of existing characters; no song lyrics as captions.

## Timeline

| time | scene | what happens |
|---|---|---|
| 0-8 | disclaimer card | text card (skip or show as-is) |
| 8-30 | Tenna's studio hall (dark world, red star carpet) | Kris + Toriel walk in. Tenna (TV head) on a stand: "Why if it isn't my two shining stars!", "You're just in time for your second take on th…", "And don't you worry, …", "Your mom will play as your sidekick since your "friend" couldn't attend in…", "So get your caboose up on stage and let's get this story going!" |
| 30-46 | stage (red curtains, speaker box) | "MIMIQUIN!! You're up!", "IT'S SHOWTIME" → white flash battle intro |
| 48-104 | battle: Kris + Toriel vs Mimiquin (mannequin) | Kris-only HUD; ACTs Check / Help; "Toriel refuses to fight."; Mimiquin copies Susie ("Mimi…"), speech "Hold still."; slash attacks; Kris drops to 4 HP; "71 HP?" |
| 104-118 | black | "Kris begged for help", "Toriel Used Flare" |
| 120-136 | stage | Mimiquin burnt (pink); Tenna "Just improvise! The story is almost complete"; Toriel "I didn't see any of t…", "Screw your story! I'm out of here!" |
| 136-160 | backstage | Tenna: "W-wait, WAIT! You're still on fire!", "No! NO!!", "What have you done to my precious stage??!", "GRAB A GLASS OF WATER, JUST ANYTH…", "Hey wait! Come…", "Great, JUUUUUST GREAT. Who would've thought that a…", "Brook T. is going to kill me for letting this happen t…" |
| 164-232 | black (Toriel + Kris) | "I'm sorry, Kris.", "I could…", "I thoug…", "Just like every o…", "Kris, I want you to know that I've been trying to hold back on thi…", "I told…", "I told myself to not use it recklessly. But only for emergencies.", "Although. I now see that I've gone too far with it…", "I think I'll move along now…", "Alone.", "I'll be okay. Please just stay safe, Kris.", "I just hope that Mr. VCR i…" — Toriel leaves; a door/shard effect |
| 244-292 | wrecked hall → stage | Kris alone. Pete (dark): "Well, well, well. Look what the cat dra…", "I don't know if I should thank you for making my…", "But why should that matter now. I no longer have any interest for revenge anymore.", "The only thing that interests me now, is YOU!", "I've been yearning…", "Let the ashes flow from our grand duel!" |
| 296-372 | white / black | "…", "B…", "Show yourself already. We both know your friend never belonged to you.", "To ME.", "As the years go by our duel will…" — VB comes out |
| 375-1230 | battle: Kris vs VB ("ENEMY INSIDE ME" music) | "Darkness constricts you…"; ACTs Check / Distract, X-Slash; VB bubbles ("Let's…", "Usually I don't gr…", "Just like I said…", "You… You stay out of this.", "The darkness… Why am…", "Something about it bothers me so much."); many hand-drawn attacks (letters E, hands, horse flies "The horse flies brought straws to stab the small horse with.", rubberhose cartoon cast, eyes, "WHY" faces, film projector, puppets); story interludes on black (720-835: "As loud and creative this world might be, is actually not where I belong.", "A beam that progressively filled a world with pure DARKNESS.", "However as time went on, there was enough DARKNESS to bring… life.", "A being who couldn't fulfill their dest…", "By who? I don't know. But they arrived with…", "And wait… and then it happened…"); "VB's agonizing fury are fading away. Their purpose has been waiting for this day to come." (1005); second phase with portrait faces (1080-1230) |
| 1230-1290 | Kris down | "Tell me, was it all worth it in the end?", "What do you have left?" — Susie arrives: "But this friend…", "But clearly I must've missed out on what made you this way to begin with.", "I'll take it from here!" |
| 1290-1500 | battle: Susie (+Kris) vs VB | Susie HUD; "Huff, puff…", "I gave those attacks my all.", "Great, so we both don't know what options there are.", "…Is a GREAT LIGHT!!", "Just make sure to find us a ONE…"; final slash |
| 1500-1545 | white | Pete and VB silhouettes, "Old friend…" |
| 1545-1672 | credits | songs used, thanks, notes (show as a credits roll like the normal route) |

## Order of work
1. Route entry: a "Weird Route" choice on the title menu (and a flag after the normal ending).
2. Cut sprites/backgrounds for the studio hall, stage, Tenna, Toriel, Mimiquin from the video.
3. Scenes 8-46 (world cutscene), battle 48-104, scenes 104-372.
4. VB battle in parts (attacks one by one, frame-matched like the normal route).
5. Susie phase, ending, credits.

## Progress
The route is played, not watched (rework after the user's feedback): no sound from the video at
all (text has voice blips: Tenna `voice/tenna.wav`, Toriel Kristal's `toriel`, Pete the normal
route's buzz; TV static `sounds/weird/static.wav`), every box waits for Z, and the player walks
Kris wherever the video has someone walking. Songs are the real tracks, supplied by the user as
files, listed in `WEIRD_SONGS` (mod.lua) by where they play; a song not yet supplied leaves silence.

Songs, read off the video's labels and credits: 50.0 Berdly Battle (Snowgrave Route) (Mimiquin),
243.5 Glowing Snow (wrecked hall), 296.5 FRIEND INSIDE ME Last Rodeo Mix (ShadowKristal), 381.5
ENEMY INSIDE ME (SaGa!), 717.5 Flashback (Excerpt), 1104.5 Eggmen On Parade (PooterStapot), 1168
The Ballad Of The Voice (PooterStapot), 1287 DEFERNULL - UNWANTED MALICE (VS Susie) (SaGa!);
credits also name Happy Town (really slowed) and That's All Folks (Cyndi). Unlabelled music plays in
Tenna's hall (10-46), backstage (136-162) and under Toriel's talk (188-242).

- [x] Title menu "Weird route (in progress)".
- [x] Part 1 (9.4-47.7), `weird_intro.lua` on the map `weird_hall` (the hall stitched from the
  video, `assets/sprites/weird/hall/bg.png`, with collision): walk Kris down the hall with Toriel
  following (actor `toriel_hood`); half way, Tenna's pitch (camera over to him); climb the stairs
  onto the stage yourself; Mimiquin slides in; "IT'S SHOWTIME!!". A few things to look at.
- [x] Mimiquin battle (48-104): `encounters/weird_mimiquin.lua`, `enemies/mimiquin.lua`, waves
  `mimi_slash` (its copy of Kris throws sword crescents) and `mimi_heart` (its cracked heart hunts
  the SOUL and clings on); Kris alone, Toriel at the side, non-lethal; Help works at <= 50 HP.
- [ ] Battle intro "Lights / Camera / ACTION!" silhouettes (48.0-50.4).
- [x] Part 2 (103.6-232.4), `weird_part2.lua`: the flipbooks cut from the video (`flip/*.lua`) on
  a scene clock (`WeirdClock`, `weird/scene.lua`) that holds at each box until Z.
- [x] The dark after Toriel leaves (map `weird_void`): a door forms; walk Kris into it.
- [x] The wrecked hall (map `weird_wrecked`, `hall/wrecked.png`): walk it; Pete speaks up by the
  stage; then the video's picture (`vid/p3c`, label removed with `vidcut --unlabel`) with Pete's
  lines held for Z, up to the start of the VB fight (376).
- [ ] Next: the VB battle (376-1230).

### Mimiquin battle, as seen in the video (47.6-104)
- 47.6 Tenna's last line is "* IT'S SHOWTIME!!" (two "!"). 48.0-50.4 battle intro on white: "Lights",
  "Camera", "ACTION!" with Kris and Toriel silhouettes (same idea as the normal route's intro).
- 50.9 battle on the stage background (`assets/sprites/weird/hall/stage.png` is that frame). HUD has
  Kris alone (150/150); Toriel stands at the far left, not in the party. Music label in the video:
  "Toby Fox Deltarune Ch.2 Berdly Battle (Snowgrave Route)". Encounter text "* Toriel refuses to fight."
- ACTs: Check / Help. Help's description, in red: "...\n<N> HP?" where N = Kris's HP - 50 (100 at 150,
  71 at 121, 0 at 4): Help only works once Kris is at 50 HP or less.
- Turn 1: Check: "* Mimiquin - The photographic fanatic\nwith the power of mimicry." / "* This mannequin
  won't wear your jacket,\nIt will wear you instead." Bubble "Hold still." 68.8 box spins in, Mimiquin
  steps right and turns into a copy of Susie (purple, axe); attack: white claw-slash crescents across
  the box (Kris 150 -> 121, hits of 29). 77.4 box spins out.
- Turn 2: "* Mimiquin mocks the way you stand." Check again (shorter). Bubble (Susie copy) "I'll make you
  eat those words." 88.8 box in; 89.8 it flashes back to the mannequin; attack: white broken-heart
  shards around the SOUL (hits 31/28/29: 121 -> 93 -> 62 -> 33 -> 4).
- Turn 3: "* Is it smoking in here or is it just me?" Help ("...\n0 HP") -> black: "Kris begged for help",
  "Toriel Used Flare" (104-118), then the burnt Mimiquin scene (120).

### Lines 119-232, read off the video (portrait in brackets)
Stage, burnt Mimiquin (pink) dancing on fire, Toriel and Kris at left:
- Toriel (no portrait, bottom box): "* I didn't see any of this in the\nscript?!"
- Tenna [eyes] (top box): "* Just improvise!\n* The story is almost complete!"
- Toriel: "* Screw your story!\n* I'm out of here!"
Backstage (wooden floor, Tenna on his stand, stage burning red at the edges):
- Tenna [yell+sweat]: "* W-wait, WAIT!\n* You're still on fire!"
- Tenna [static "* K"] then [yell]: "* No!\n* NO!!\n* NOOOOO!!!"
- Tenna [yell]: "* What have you done to my\nprecious stage?!"
- Tenna [yell]: "* You there!!\n* Grab the fire extinguishers!"
- Tenna [frown]: "* Grab buckets, bottles-" (cut off)
- Tenna [frown]: "* GRAB A GLASS OF WATER, JUST\nANYTHING TO SAVE MY BABY!!"
- Tenna [static "* K"] then [yell]: "* Hey wait!\n* Come back!!"
- Tenna [static "* KSSSH"] then [angry, red eyes]: "* Great, JUUUUUST GREAT.\n* Who would've thought that\na mimic would be flammable."
- Tenna [angry]: "* Brook T. is going to kill me\nfor letting this happen to..."
Black, Kris and Toriel (Toriel's portrait hooded, then hood down from "Although."):
- "* ...", "* I'm sorry, Kris.", "* I didn't expect things to\nend up like this.",
  "* I couldn't help myself after\nhearing your scream for help.",
  "* I thought that the actor guy\nwere about to badly hurt you.", "* Just like every other actor\nwe've...",
  "* Seen...", "* Kris, I want you to know that\nI've been trying to hold back\non this strange...",
  "* [red]\"Fire magic\"", "* I told myself to not use it\nrecklessly.\n* But only for emergencies.",
  [hood down] "* Although.\n* I now see that I've gone too\nfar with it...",
  "* I think I'll move along now...\n* I need a moment to process\nall this", "* Alone.",
  "* I'll be okay.\n* Please just stay safe, Kris.\n* I'll be near if you need me.",
  "* I just hope that Mr. VCR\nis alright."
