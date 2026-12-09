# Keep going without waiting: a do-it-yourself guide

Everything here works from a phone, an Android tablet or a Chromebook. Nothing needs your PC.

---

## 1. Get builds of every version, any time (automatic)

Every time something changes on `main`, GitHub builds **all six versions** for you, in about
3-5 minutes:

| File | What it's for |
|---|---|
| `PeteVB.apk` | Android (tablet/phone) |
| `PeteVB.html` | Any browser, including iPhone: one file, just open it |
| `PeteVB-website.zip` | The web version as a little website (index.html + parts) |
| `Kristal-PeteVB.zip` | PC: unzip, run `Play-PeteVB.bat` |
| `PeteVB.love` | LÖVE 11.5 on any computer |
| `petevb-mod.zip` | Just the mod folder, for an existing Kristal |

**Where they appear:** github.com/Jordanjlj9/petevb → **Releases** → **Latest build**
(github.com/Jordanjlj9/petevb/releases/tag/latest). Tap a file to download it.

**Check a build:** the **Actions** tab. A yellow dot means it's still building. A green tick
means it's done. A red X means something broke: tap it to see the error.

**Build by hand without changing anything:** Actions → **Build all versions** → **Run workflow**.

### One-time setup (2 minutes, all from the GitHub website)

1. **A playable web link that updates itself.** Go to Settings → Pages → *Build and deployment*
   → Source: **GitHub Actions**. After the next build, the game is at
   **https://jordanjlj9.github.io/petevb/** (works on iPhone too).
2. **Keep the same APK signature as the APKs I made.** If you skip this, Android may make you
   uninstall the old APK once before installing a GitHub-built one. Go to Settings → Secrets and
   variables → Actions → **New repository secret**, and add two:
   - Name `KEYSTORE_B64`: paste the whole contents of the `KEYSTORE_B64.txt` file I sent you.
   - Name `KEYSTORE_PASS`: the value is `petevbkey`.

   (Secrets stay hidden even though the repo is public. Don't paste the key anywhere else.)

---

## 2. Editing from a phone, tablet or Chromebook

- **Small edits (a line of text, a number):** open the file on github.com → pencil icon ✏️ →
  edit → **Commit changes**. That commit starts a new build automatically.
- **Bigger edits:** change `github.com` to `github.dev` in the address bar (or press `.` on
  a keyboard while looking at the repo). You get a full code editor in the browser with search
  across all files. Commit from the Source Control tab (the branch icon on the left).
- **Upload a file (a song, a sprite):** open the folder on github.com → **Add file** → **Upload files**.
- **Test the game on a Chromebook without waiting for builds:** Settings → Advanced → Developers
  → turn on the Linux environment, then in the Linux terminal:
  ```bash
  sudo apt update && sudo apt install -y love git
  git clone https://github.com/KristalTeam/Kristal.git && cd Kristal
  git checkout 6a976a96060e42b997275f75cd7953ddb2aec2d7
  git clone https://github.com/Jordanjlj9/petevb.git mods/petevb
  love . --mod petevb --auto-mod-start
  ```
  After changing files on GitHub, run `cd mods/petevb && git pull && cd ../..` and start it again.
  (Debian's LÖVE is 11.4. Kristal runs on it, but if something looks off, the GitHub-built APK
  or web build is the real check.)

---

## 3. Where things are

| What | File |
|---|---|
| Title menu | `scripts/objects/PeteMenu.lua` |
| Normal route fight | `scripts/battle/encounters/pete_vb.lua`, `scripts/battle/enemies/pete_vb.lua`, `scripts/battle/waves/pete_*.lua` |
| Weird route, part 1 (Tenna's hall → Mimiquin) | `scripts/world/cutscenes/weird_intro.lua`, map `scripts/world/maps/weird_hall/` |
| Mimiquin battle | `scripts/battle/encounters/weird_mimiquin.lua`, `enemies/mimiquin.lua`, `waves/mimi_*.lua` |
| Part 2 (fire, backstage, Toriel) | `scripts/world/cutscenes/weird_part2.lua` (lines are in `PAGES` at the top) |
| The dark + door, wrecked hall, Pete's scene | `scripts/world/cutscenes/weird_part3.lua`, maps `weird_void`, `weird_wrecked` |
| Songs (which file plays where) | `WEIRD_SONGS` near the top of `mod.lua` |
| Voices (looping talking sounds) | `VOICE_LOOPS` in `mod.lua`, files `assets/sounds/voice_*_loop.wav` |
| Characters (portraits, voices) | `scripts/data/actors/*.lua` |
| Notes on the weird video (timeline, every line) | `docs/WEIRD_ROUTE.md` |
| The build scripts | `build/build_all.sh`, `.github/workflows/build.yml` |

---

## 4. Quick recipes

### Change what someone says
Find the line (search in github.dev, Ctrl+Shift+F), edit the text between the quotes.
`\n` starts a new line in the box, `* ` starts a new sentence. Colours work like this:
`[color:yellow]FRIEND[color:reset]`.

### Put in a real song when you find it
1. Upload the song (mp3 is fine, no need to convert) to `assets/music/weird/` with the
   name from the table below, e.g. `hall.mp3`.
2. **Delete the old file with the same name but a different ending** (e.g. `hall.ogg`). Otherwise
   two songs share a name and the game may pick the old one.

| Name | Plays | Right now |
|---|---|---|
| `hall` | Tenna's hall | a short loop cut from the recording |
| `backstage` | Tenna panicking backstage | a short loop cut from the recording |
| `toriel` | Toriel's talk in the dark | the recording's music (clean) |
| `eggmen_on_parade` | VB fight, later (1104.5 in the video) | not yet |
| `ballad_of_the_voice` | VB fight, later (1168) | not yet |

To make a new song name, add a line to `WEIRD_SONGS` in `mod.lua`, then play it with
`playWeirdSong("yourname")` in a cutscene, or `self.music = weirdSong("yourname")` in an encounter.

### Give a character a looping voice like Pete's
1. Upload a short clip (about 1 second) of them talking as `assets/sounds/voice_NAME_loop.wav`.
   The clip must be .wav.
2. In `mod.lua`, add `NAME = { "voice_NAME_loop", 0.75 },` inside `VOICE_LOOPS`
   (0.75 is the volume).
3. In their actor file (`scripts/data/actors/...`), set `self.voice = "NAME"`.

### Add something to look at in a map
In the map's `data.lua` (e.g. `scripts/world/maps/weird_hall/data.lua`), add a line in the
`objects` layer:
```lua
look(300, 262, 30, 16, "* First box of text.", "* Second box."),
```
The numbers are x, y, width and height in the video's pixels (the backdrop picture's own pixels).

### Skip straight to a part while testing
In `scripts/world/cutscenes/pete_menu.lua`, change the line
`return cutscene:gotoCutscene("weird_intro", "start")` to one of these:
- `"weird_part2", "start"` for after Mimiquin
- `"weird_test", "void"` for the dark with the door
- `"weird_test", "wrecked"` for the wrecked hall
- `"weird_test", "vb"` for the VB fight

Put the line back before you're done.

(`scripts/world/cutscenes/weird_test.lua` has the jumps that load a map first: `"weird_test", "void"`,
`"weird_test", "wrecked"` and `"weird_test", "vb"` for the VB fight itself.)

---

## 5. The VB fight: what's left, and everything you need for it

The VB fight's turn structure is already in (see `scripts/battle/encounters/weird_vb.lua` and
`scripts/battle/enemies/vb.lua`). Every turn's text, ACT, speech bubble and X-Slash is there,
read off the video. The **attacks are simple stand-ins** for now. Making each one look like the
video is the main job left. Each attack is one file in `scripts/battle/waves/`.

### The turns, as in the video (video times in seconds)

| Turn | Encounter text | You pick | VB says | Attack |
|---|---|---|---|---|
| 1 (381) | `* Darkness constricts you...` / `* TP Gain reduced outside of FRIEND...` | Check | "Let's give this studio one last dance." / "A grand finale to remember by." / ♪ | 407-418: box spins in, E/Y letters, a green screaming horse dashes through |
| 2 (419) | `* The screen is still burning.` | Friend In Need | "Usually I don't grant requests like this." / "But today is a new day." / "So go on these "Friends" will do the trick." | 431-440: skull heads ("Friends") around the SOUL; VB: "Move around. Get as many as you can."; then they all rush in (29 damage) |
| 2b | | | "Just like I said." / "I DON'T usually grant requests and it'll stay that way." / "You're too trusting." / "You're too trusting. That disturbs me." / ♪ | 456-467: long white arms with strings |
| 3 (468) | `* So much talk yet nothing to say.` / `* "Friend In Need" changed into "???".` | Distract | "What is the meaning of this. Stop it." → X-Slash | 494-516: horses and horse flies |
| 4 (516) | `* A wild human has joined the battle.` | Distract | "This again? What do you hope to gain by doing this?" → X-Slash → "You. You stay out of this." / ♪ | 539-557: tall box, puppet creature on strings |
| 5 (558) | `* The horse flies brought straws to stab the small horse with.` / `* It was the horse mosquito's idea.` | Distract | "Is it just me or do I have this strong sense of deja vu?" → X-Slash | 575-602: cowboy with a gun; eyes in the dark; giant striped mouth; green shield blocking pink bullets |
| 6 (602) | `* An odd sense of malice could be felt on that shield.` | Distract | "Hey, has no one ever taught you that it's rude to stare at a stranger?" / "Especially when they know that you're there." → X-Slash → "..." / "The darkness..." / "The darkness... Why am I getting this feeling that I've seen it before." / ♪ | 630-645: boot stomp; winged creature dropping knives |
| 7 (645) | `* Incoherent ramblings stabs behind your back.` / `* Coherent laughing stabs your front.` | Distract | "At this rate even you have to realize how old this got." → X-Slash → "..." / "The darkness..." / "The darkness... The darkness..." / "So" / "Something about it bothers me so much." / ♪ | 672-690: shield again, big spiky face, green capsules |
| 8 (690) | `* The burnt air crackles red with freedom.` (+ a flickering grey glitch line) | Distract | "This feeling... The air... This... World..." / "Yes, it's all coming back to me." / "And it all began with-" → X-Slash → black → "THE DARKNESS" | (then the flashback, 717.5: song `flashback`) |

**ACTs:**
- Check: `* VB - The purest form of darkness clouded with fury towards the world.` /
  `* A being who will live as he died.` `* A FRIEND on the inside.` The spotlight flickers on
  during the second line (video 395.0-396.3).
- X-Slash: "Physical damage", 25% TP. It's greyed out because TP gain is cut.
- Friend In Need: "Need a hand? =)". Its text is `* You kindly ask the floating head to restore your TP.`
- Distract: "Catch me if you can." Its text is `* You flew around like an annoying insect.` /
  `* VB couldn't help but watch how annoying it is.` (On the last turn: `* VB couldn't help but watch...?`)
  Then the screen goes dark for a moment, only the SOUL shows, and Kris X-Slashes: 3 hits
  (529 / 531 / 525). VB's HP goes 100% → 87% → 74% → 60% → 47% → 34% → ...

**Kris** lies on the floor until the first Distract, then stands with the sword.
**HP in the video:** 150 → 121 (heads) → 93 → 78 → 52.

### Recipe: make one attack look like the video
1. Watch that stretch of the video at 0.25x speed and note what moves where and when.
2. Cut the pictures you need:
   - from the sprite sheet (the official one has VB's heads, "FRIEND INSIDE ME" letters,
     SLAM!/POW!/KA-BLAM!, the gun and the cowboy), or
   - from the video. The sprites are 320x240 "native" pixels: the video is 1440x1080 inside the
     1920 frame, so each native pixel is 4.5 video pixels.
3. Put them in `assets/sprites/weird/vb/`.
4. Edit the wave file. Here's a complete small wave to copy as a starting point. It drops
   letters from the top that you dodge:
```lua
-- scripts/battle/waves/vb_example.lua
local Wave, super = Class(Wave)

function Wave:init()
    super.init(self)
    self.time = 8          -- seconds the attack lasts
    self:setArenaSize(142, 142)
end

function Wave:onStart()
    -- every 0.25 s, a bullet falls from a random spot above the box
    self.timer:every(0.25, function()
        local arena = Game.battle.arena
        local x = arena.left + love.math.random(10, arena.width - 10)
        local bullet = self:spawnBullet("weird/vb/pellet", x, arena.top - 20)
        bullet.physics.speed_y = 4
        bullet.damage = 10      -- HP lost on a hit
    end)
end

return Wave
```
   For your own picture instead of the default bullet, make a bullet file:
```lua
-- scripts/battle/bullets/vb_letter.lua
local Bullet, super = Class(Bullet)
function Bullet:init(x, y)
    super.init(self, x, y, "weird/vb/letter_e")   -- assets/sprites/weird/vb/letter_e.png
    self.damage = 10
end
return Bullet
```
   and spawn it with `self:spawnBullet("vb_letter", x, y)`.
5. To use the wave, put its file name (without `.lua`) in that turn's entry in `TURNS` at
   the top of `scripts/battle/encounters/weird_vb.lua`.

The normal route's attacks (`scripts/battle/waves/pete_*.lua`) are full, worked examples of
everything: bullets with pictures, timing to the music, the box moving, things flying in.

---

## 6. If a build fails (red X in Actions)
Tap the run → the **build** job → the red step. The last lines say what broke. The usual
causes are a typo in a `.lua` file (a missing `end`, a missing `,` between table entries, or
a quote left open), or a file name that doesn't match. Fix it the same way, commit, and it
rebuilds.

## 7. When I'm back
Tell me which turn or attack you got to, or just "continue". Everything is in the repo, so I
pick up from whatever you changed.
