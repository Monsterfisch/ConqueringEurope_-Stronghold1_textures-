-- Between the songs Crusader plays its short flute and oud tunes (oud_01-24, flt_01-19), a few in
-- a row, then a pause. Each of them plays a whole calm Stronghold song instead, so no tune stops
-- in the middle of a phrase. A later override wins over the folder's own files.
local INTERLUDE_SONGS = {
  "apaneintheglass", "caravan_ambient", "trancefusion", "crusader_solo", "thelastdrop", "caravan",
  "sandalmaker", "dar meshq", "monks1", "stainedglass1", "flt_narr1",
}

local function playSongsAsInterludes()
  -- plugins have no io; the framework resolves the plain ucp/plugins/<name>/ path itself
  local resolve = (type(io) == "table" and io.resolveAliasedPath) or function(p) return p end
  local dir = resolve("ucp/plugins/ConqueringEurope/music/fx/music/"):gsub("\\", "/")
  if dir:sub(-1) ~= "/" then dir = dir .. "/" end
  local n = 0
  local function map(tune)
    local song = INTERLUDE_SONGS[n % #INTERLUDE_SONGS + 1]
    n = n + 1
    modules.files:overrideFileWith("fx\\music\\" .. tune .. ".raw", dir .. song .. ".raw")
  end
  for i = 1, 24 do map(string.format("oud_%02d", i)) end
  for i = 1, 19 do map(string.format("flt_%02d", i)) end
end

return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringEurope/resources/')
    -- Stronghold's songs in place of Crusader's (music/fx/music)
    if type(config) ~= "table" or config.music ~= false then
      modules.files:registerFileSource('ucp/plugins/ConqueringEurope/music/')
      playSongsAsInterludes()
    end
  end,

  disable = function(self, config)

  end,
}