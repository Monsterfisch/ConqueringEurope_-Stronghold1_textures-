-- European weather for Map Weather (format: the Map Weather README): rain in three depths, ground
-- fog that gathers over water and marsh, two cloud layers that show when zoomed out, rain drops on
-- the camera lens, gales that sway the trees, hail showers and dark thunderstorms with lightning,
-- with rain, hail and wind sounds, and black smoke over fires. The weather
-- drifts between clear skies, morning mist, drizzle, rain, downpours and rare thunderstorms.
-- Enemy lords attacking the player make the wet and stormy states likelier and longer.
-- Speeds and wind are pixels per 1/60 s; dwell, fade and linger times are seconds.
local DIR = "ucp/plugins/ConqueringEurope/weather/"

-- at night (Map Weather's experimental night): buildings lit in 3D, with their own few lights where
-- somebody is home or at work or on the walls, and the shapes of walls, goods, rocks and plants
local NIGHT = { models = DIR .. "night/buildings.depth", sprites = DIR .. "night/small.sprites" }

local WEATHER = {
  night = NIGHT,
  particles = {
    color = { 175, 188, 205 },
    per = 160,
    max = 12000,
    layers = {
      { name = "rain", share = 50, size = { 1.4, 1.8 }, stretch = 10, speed = { 5, 6.5 }, alpha = 0.3,
        wind = 3.6, soft = 0.6, slant = 1, depth = 0.85, steady = true, color = { 150, 156, 165 } },
      { name = "rain", share = 35, size = { 1.8, 2.3 }, stretch = 11, speed = { 7, 9 }, alpha = 0.4,
        wind = 4.2, soft = 0.6, slant = 1, depth = 0.85, steady = true, color = { 150, 156, 165 } },
      { name = "rain", share = 15, size = { 2.3, 3 }, stretch = 12, speed = { 10, 12 }, alpha = 0.45,
        wind = 4.8, soft = 0.6, slant = 1, depth = 0.85, steady = true, color = { 150, 156, 165 } },
      -- hail stones: round, bright and fast, only in the hail state
      { name = "hail", optIn = true, share = 60, size = { 2, 3.2 }, stretch = 1.2, speed = { 13, 17 },
        alpha = 0.9, wind = 0.7, soft = 0.25, depth = 0.5 },
    },
  },
  sheets = {
    -- cloud shadows: dark patches on the ground that drift with the wind on fair days
    { name = "shadows", image = DIR .. "clouds.tga", color = { 14, 18, 32 }, alpha = 0.22, cover = 1.5,
      texel = 9, depth = 1, wind = 1 },
    -- ground fog in three layers: a soft base, long wisps drifting one way and small patches
    -- another; thick on and around rivers, marsh and moats, none on high ground
    { name = "fog", image = DIR .. "fog.tga", color = { 205, 210, 215 }, alpha = 0.38, texel = 3,
      depth = 1, wind = 0.3, drift = { 0.15, 0.05 },
      terrain = { wet = 1.6, near = 6, high = { 40, 90 } } },
    { name = "fogWisps", image = DIR .. "fog2.tga", color = { 205, 210, 215 }, alpha = 0.34, texel = 5,
      depth = 1, wind = 0.5, drift = { -0.12, 0.03 },
      terrain = { wet = 1.6, near = 6, high = { 40, 90 } } },
    { name = "fogPatches", image = DIR .. "fog3.tga", color = { 205, 210, 215 }, alpha = 0.28, texel = 2,
      depth = 1, wind = 0.2, drift = { 0.06, -0.1 },
      terrain = { wet = 1.6, near = 6, high = { 40, 90 } } },
    -- the dark of a thunderstorm sky over the whole battlefield
    { name = "gloom", image = DIR .. "gloom.tga", color = { 20, 24, 38 }, alpha = 0.3, texel = 32, depth = 0 },
    -- clouds: grey and thick in wet weather, never above half opacity; zooming in they swell and
    -- fade as the view sinks through them
    { name = "cloudsLow", image = DIR .. "clouds.tga", color = { 235, 238, 242 }, dark = { 92, 98, 110 },
      alpha = 0.5, cover = 2.5, texel = 6, wind = 1, zoom = { 0.5, 1 } },
    { name = "cloudsHigh", image = DIR .. "clouds.tga", color = { 248, 249, 252 }, dark = { 120, 126, 138 },
      alpha = 0.45, cover = 2.5, texel = 10, wind = 1.5, zoom = { 0.4, 0.9 } },
  },
  lightning = { color = { 235, 240, 255 }, alpha = 0.45,
    -- a clap after each flash, one of four at random, later ones farther and quieter
    thunder = { file = { DIR .. "sounds/thunder1.wav", DIR .. "sounds/thunder2.wav",
      DIR .. "sounds/thunder3.wav", DIR .. "sounds/thunder4.wav" }, volume = 1, delay = { 0.3, 3 } } },
  -- rain, hail and birds, louder zoomed in
  sounds = {
    { name = "rain", file = { DIR .. "sounds/rain.wav", DIR .. "sounds/rain1.wav",
      DIR .. "sounds/rain2.wav", DIR .. "sounds/rain3.wav", DIR .. "sounds/rain4.wav" }, volume = 1, zoom = { 0.5, 1.5 }, far = 0.45 },
    { name = "hail", file = DIR .. "sounds/hail.wav", volume = 1, zoom = { 0.5, 1.5 }, far = 0.45 },
    -- birds while it is dry: the game's own bird loops, louder copies
    { name = "birds", time = "day", file = { DIR .. "sounds/birdsloop_01.wav", DIR .. "sounds/birdsloop_02.wav" }, volume = 1,
      zoom = { 0.6, 2 }, far = 0.02 },
    -- at night (Map Weather's experimental night): crickets and now and then an owl instead of the
    -- birds, frogs near marsh (made for these packs, see CREDITS.md)
    { name = "crickets", file = DIR .. "sounds/crickets.wav", volume = 0.8, time = "night", zoom = { 0.6, 2 }, far = 0.05 },
    { name = "owl", file = { DIR .. "sounds/owl1.wav", DIR .. "sounds/owl2.wav" }, volume = 0.7, time = "night",
      zoom = { 0.6, 2 }, far = 0.15 },
    { name = "frogs", file = DIR .. "sounds/frogs.wav", volume = 0.8, time = "night", terrain = "marsh",
      zoom = { 0.6, 2 }, far = 0.05 },
  },
  -- the air shimmers over fires (no hot days here: only fires)
  heat = { amount = 2, size = 24, speed = 1, fire = 1 },
  -- dark smoke over fires: the more tiles burn, the thicker and taller the column
  -- the puff picture: weather/smoke.png (its colours and transparency); color is used without it
  smoke = { color = { 30, 28, 27 }, sprite = DIR .. "smoke.png", alpha = 0.35, rate = 0.8, height = 1 },
  -- rain drops on the camera lens, like on a window pane: big ones run down and leave wet trails
  lens = { size = { 6, 24 }, max = 768, rate = 2, fine = 110, slide = 0.45, speed = { 60, 170 }, life = { 1.5, 4 },
    alpha = 0.7 },
  -- drawn and timed as Map Weather 1.0.1 to 1.0.3 did
  draw = "screen", blend = "dither", timing = "game", pause = "wait", windTurn = "round", newGame = "fresh",
  states = {
    -- sunny: a few high clouds, no fog; the weather comes back here after every wet spell
    { name = "clear", density = 0, wind = 0.2, sounds = { birds = 1, crickets = 1, owl = 1, frogs = 1 }, dwell = { 240, 600 }, fade = { 20, 40 },
      sheets = { shadows = 1, cloudsHigh = 0.25 },
      next = { mist = 0.45, drizzle = 0.4, storm = 0.15 } },
    { name = "mist", density = 0, wind = 0.1, cover = 0.2, shade = 0.1, sounds = { birds = 0.5, crickets = 0.5, owl = 0.5, frogs = 0.5 }, dwell = { 60, 150 }, fade = { 20, 40 },
      sheets = { shadows = 0.3, fog = 1, cloudsLow = 0.4, cloudsHigh = 0.3 },
      next = { clear = 0.85, drizzle = 0.15 } },
    { name = "drizzle", density = 0.25, haze = 0.08, speed = 0.8, wind = 0.4, lens = 0.15, cover = 0.35, shade = 0.3,
      sounds = { rain = 0.35 }, dwell = { 120, 300 }, fade = { 10, 20 },
      sheets = { shadows = 0.35, fog = 0.55, cloudsLow = 0.8, cloudsHigh = 0.7 },
      next = { clear = 0.5, mist = 0.15, rain = 0.35 } },
    -- a dry gale: few drops, strong gusts, trees and flags swaying hard
    { name = "storm", density = 0.12, haze = 0.08, speed = 1.1, wind = 2.5, gust = 1.6, turbulence = 0.4, trees = 1,
      cover = 0.9, shade = 0.75, sounds = { rain = 0.15 },
      lens = 0.05, dwell = { 60, 150 }, fade = { 10, 20 }, cooldown = 300,
      sheets = { gloom = 0.2, cloudsLow = 1, cloudsHigh = 1 },
      next = { clear = 0.55, rain = 0.25, thunderstorm = 0.2 } },
    { name = "rain", density = 0.55, haze = 0.14, wind = 0.8, lens = 0.4, trees = 0.25, cover = 0.6, shade = 0.55,
      sounds = { rain = 0.7 }, dwell = { 90, 240 }, fade = { 10, 20 },
      sheets = { fog = 0.4, gloom = 0.1, cloudsLow = 1, cloudsHigh = 0.8 },
      next = { clear = 0.3, drizzle = 0.35, storm = 0.05, downpour = 0.2, hail = 0.05, thunderstorm = 0.05 } },
    { name = "downpour", density = 0.85, haze = 0.2, speed = 1.15, wind = 1.2, lens = 0.8, trees = 0.6,
      cover = 0.8, shade = 0.8, sounds = { rain = 1 }, gust = 0.8, turbulence = 0.2,
      dwell = { 60, 150 }, fade = { 8, 15 },
      sheets = { fog = 0.35, gloom = 0.35, cloudsLow = 1, cloudsHigh = 1 },
      next = { clear = 0.25, rain = 0.45, hail = 0.1, thunderstorm = 0.2 } },
    -- a short hail shower: rain turns into fast white stones
    { name = "hail", density = 0.8, haze = 0.18, speed = 1.1, wind = 1, gust = 0.8, turbulence = 0.2, trees = 0.6,
      cover = 0.85, shade = 0.85, sounds = { hail = 1, rain = 0.4 },
      lens = 0.3, layers = { hail = 1, rain = 0.35 }, dwell = { 20, 60 }, fade = { 4, 8 }, cooldown = 900,
      sheets = { gloom = 0.4, cloudsLow = 1, cloudsHigh = 1 },
      next = { clear = 0.35, rain = 0.45, downpour = 0.2 } },
    { name = "thunderstorm", density = 1, haze = 0.22, speed = 1.2, wind = 1.5, lens = 1, trees = 1,
      cover = 1, shade = 1, sounds = { rain = 1 }, gust = 1.4, turbulence = 0.35, lift = 0.3,
      dwell = { 45, 120 }, fade = { 8, 12 }, fadeOut = { 15, 25 }, cooldown = 600, lightning = { 6, 20 },
      sheets = { fog = 0.3, gloom = 1, cloudsLow = 1, cloudsHigh = 1 },
      next = { clear = 0.35, rain = 0.35, downpour = 0.2, hail = 0.1 } },
  },
  start = "clear",
  motionStart = 0.6,
  variation = 0.15,
  pressure = { attacks = { 1.3, 1.6, 2.2 }, linger = { 15, 30 } },
  windChange = { 20, 40 },
  windEase = 4,
}

-- Takes a sheet out of the weather and out of every state.
-- The fog is three layers with their own shapes, sizes and drift, so where they overlap its
-- shape keeps changing; the wisps and patches follow the main layer's weight in every state.
for _, st in ipairs(WEATHER.states) do
  if st.sheets and st.sheets.fog then
    st.sheets.fogWisps = st.sheets.fog
    st.sheets.fogPatches = st.sheets.fog
  end
end

local function dropSheet(name)
  for i = #WEATHER.sheets, 1, -1 do
    if WEATHER.sheets[i].name == name then table.remove(WEATHER.sheets, i) end
  end
  for _, st in ipairs(WEATHER.states) do st.sheets[name] = nil end
end

-- Takes a state out of every state's next choices (it is then never reached).
local function dropState(name)
  for _, st in ipairs(WEATHER.states) do st.next[name] = nil end
end

local function configure(config)
  if config.storms == false then dropState("storm") end
  if config.hail == false then dropState("hail") end
  if config.fog == false then
    dropSheet("fog")
    dropSheet("fogWisps")
    dropSheet("fogPatches")
  end
  if config.clouds == false then
    dropSheet("shadows")
    dropSheet("cloudsLow")
    dropSheet("cloudsHigh")
  end
  if config.lens == false then WEATHER.lens = nil end
  if config.smoke == false then WEATHER.smoke = nil end
  if config.sounds == false then
    WEATHER.sounds = nil
    WEATHER.lightning.thunder = nil
    for _, st in ipairs(WEATHER.states) do st.sounds = nil end
  end
  if config.thunderstorms == false then
    for _, st in ipairs(WEATHER.states) do
      st.lightning = nil
      st.next.thunderstorm = nil
    end
  end
end

return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringEurope/resources/')
    if type(config) ~= "table" then config = {} end
    if config.weather ~= false then
      configure(config)
      -- the game's wind sounds, replaced while the weather is on
      if config.sounds ~= false then
        modules.files:registerFileSource('ucp/plugins/ConqueringEurope/weather-sounds/')
      end
      modules["map-weather"]:setWeather(WEATHER)
    end
  end,

  disable = function(self, config)

  end,
}
