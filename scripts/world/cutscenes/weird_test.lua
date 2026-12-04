-- For testing: jump straight into a later part of the weird route (see docs/DIY_GUIDE.md,
-- "Skip straight to a part while testing").
return {
    void = function(cutscene)
        WEIRD_SAVED = WEIRD_SAVED or { party = Game.party, temp = Game.temp_followers }
        Game.party = { Game:getPartyMember("kris") }
        Game.temp_followers = {}
        cutscene:loadMap("weird_void", "spawn", "down")
        return cutscene:gotoCutscene("weird_part3", "void")
    end,
    wrecked = function(cutscene)
        WEIRD_SAVED = WEIRD_SAVED or { party = Game.party, temp = Game.temp_followers }
        Game.party = { Game:getPartyMember("kris") }
        Game.temp_followers = {}
        cutscene:loadMap("weird_wrecked", "spawn", "right")
        playWeirdSong("wrecked")
    end,
    vb = function(cutscene)
        WEIRD_SAVED = WEIRD_SAVED or { party = Game.party, temp = Game.temp_followers }
        Game.party = { Game:getPartyMember("kris") }
        Game.temp_followers = {}
        cutscene:loadMap("weird_wrecked", "spawn", "right")
        return cutscene:gotoCutscene("weird_part3", "fight")
    end,
}
