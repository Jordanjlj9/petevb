-- The Grand Finale's captions: the lines along the bottom of the stage (r4 114-143.5) that light up
-- yellow word by word.
--
-- Each line is { start, fully lit, "text" } or { start, fully lit, "text", gone }:
--   start      when the line appears (grey), in seconds of the recording (the stage starts at 113.6)
--   fully lit  when the last word has turned yellow (the words light up evenly in between;
--              the same number as start means the whole line lights up at once)
--   text       the words (use plain ASCII; the line is centred automatically)
--   gone       optional: when the line disappears (otherwise it stays until the next line starts)
--
-- The timings below match the recording. Change the words to whatever you like; the very last
-- line leads straight into "SOUL" appearing under the head, so it reads best if it ends that way.
return {

    { 114.0, 114.5, "Howdy, howdy!" },
    { 115.0, 115.0, "Step right up!" },
    { 116.0, 117.25, "It's the BIIIIIIIIG SHOWDOWN!" },
    { 118.0, 119.5, "Hold onto yer hats, folks!" },
    { 120.25, 123.0, "My little pardner's in the spotlight!" },
    { 124.0, 124.25, "Round 'em up!" },
    { 124.5, 125.0, "Don't be shy now!" },
    { 125.5, 126.0, "Pick a volunteer!" },
    { 126.25, 126.75, "Any one'll do!" },
    { 127.0, 127.75, "Give us a holler!" },
    { 128.0, 128.5, "Stomp them boots!" },
    { 129.0, 129.25, "Can ya feel it?" },
    { 129.5, 130.25, "Here we go-o!" },
    { 130.5, 131.75, "Twirl that Lightner like a lasso!" },
    { 132.25, 133.5, "Keep 'em up off the dang ground!" },
    { 133.75, 134.25, "Up high!" },
    { 134.5, 135.0, "Down low!" },
    { 135.25, 136.0, "Now watch real close!" },
    { 136.25, 136.75, "YEE-HAW!", 137.0 },
    { 137.5, 138.5, "Ridin' high on the range!" },
    { 138.75, 140.25, "Spinnin' round like a tumbleweed in a twister!!!" },
    { 140.5, 141.75, "Now settle up, it's time to pay yer dues!" },
    { 142.0, 142.5, "And as fer me...!" },
    { 142.75, 143.25, "I'LL BE TAKIN' YER", 143.5 },
}
