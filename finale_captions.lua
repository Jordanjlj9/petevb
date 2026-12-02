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
-- The timings below match the recording (measured at 10 fps: when each line appears and when its
-- last word lights up). Change the words to whatever you like; the very last
-- line leads straight into "SOUL" appearing under the head, so it reads best if it ends that way.
return {

    { 114.1, 114.6, "Howdy, howdy!" },
    { 115.0, 115.0, "Step right up!" },
    { 115.9, 117.3, "It's the BIIIIIIIIG SHOWDOWN!" },
    { 118.1, 119.4, "Hold onto yer hats, folks!" },
    { 120.1, 122.9, "My little pardner's in the spotlight!" },
    { 123.9, 124.3, "Round 'em up!" },
    { 124.5, 125.1, "Don't be shy now!" },
    { 125.4, 126.1, "Pick a volunteer!" },
    { 126.2, 126.7, "Any one'll do!" },
    { 127.0, 127.7, "Give us a holler!" },
    { 127.9, 128.5, "Stomp them boots!" },
    { 128.9, 129.4, "Can ya feel it?" },
    { 129.6, 130.1, "Here we go-o!" },
    { 130.6, 131.8, "Twirl that Lightner like a lasso!" },
    { 132.2, 133.5, "Keep 'em up off the dang ground!" },
    { 133.7, 134.2, "Up high!" },
    { 134.5, 135.1, "Down low!" },
    { 135.3, 136.0, "Now watch real close!" },
    { 136.1, 136.5, "YEE-HAW!", 137.0 },
    { 137.4, 138.4, "Ridin' high on the range!" },
    { 138.7, 140.2, "Spinnin' round like a tumbleweed in a twister!!!" },
    { 140.5, 141.7, "Now settle up, it's time to pay yer dues!" },
    { 141.9, 142.5, "And as fer me...!" },
    { 142.7, 143.1, "I'LL BE TAKIN' YER", 143.4 },
}
