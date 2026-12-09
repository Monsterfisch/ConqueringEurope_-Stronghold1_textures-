return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringEurope/resources/')
    -- Stronghold's songs in place of Crusader's (music/fx/music)
    if type(config) ~= "table" or config.music ~= false then
      modules.files:registerFileSource('ucp/plugins/ConqueringEurope/music/')
    end
  end,

  disable = function(self, config)

  end,
}