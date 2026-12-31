-- Bouwt elk tabblad met een nagebootste GUI. Vangt Lua-fouten en ontbrekende teksten, niet het uiterlijk.
package.path = "mod/rungworks-sortline/?.lua;" .. package.path

local sleutels = {}
local function verzamel(c)
  if type(c) ~= "table" then return end
  if type(c[1]) == "string" and c[1]:match("^rungworks%-sortline%.") then sleutels[c[1]:sub(#"rungworks-sortline." + 1)] = true end
  for _, v in pairs(c) do verzamel(v) end
end

local function element(d, ouder)
  local e = { state = d.state, valid = true, kinderen = {}, tags = d.tags or {}, name = d.name, type = d.type, style = {}, text = d.text,
    elem_value = nil, parent = ouder }
  verzamel(d.caption); verzamel(d.tooltip)
  e.add = function(c)
    assert(c.type, "element zonder type")
    local k = element(c, e)
    e.kinderen[#e.kinderen + 1] = k
    if k.name then e[k.name] = k end
    return k
  end
  e.clear = function()
    for _, k in ipairs(e.kinderen) do k.valid = false; if k.name then e[k.name] = nil end end
    e.kinderen = {}
  end
  e.destroy = function() e.valid = false; if ouder and e.name then ouder[e.name] = nil end end
  return e
end

local function alle(e, uit)
  uit = uit or {}
  uit[#uit + 1] = e
  for _, k in ipairs(e.kinderen) do alle(k, uit) end
  return uit
end

defines = { direction = { north = 0, east = 4, south = 8, west = 12 }, wire_connector_id = {}, wire_origin = {},
  inventory = { chest = 1 } }
game = { tick = 1000, print = function() end }
rendering = { draw_circle = function() end }
script = { raise_event = function() end }

local sorter = require("core.sorter")
local kist = { valid = true, unit_number = 7, position = { x = 1.5, y = 2.5 }, surface = { index = 1 } }
storage = { s = sorter.nieuw(), vulgrens = 0.7, bronnen = {}, ring = { banden = {}, rol = {} },
  uitgangen = { [3] = { rol = "klant", naam = "7", kist = kist, splitter = { valid = true, position = { x = 0, y = 0 } } } },
  storingen = { { code = "geen_aanbod", tick = 999, plek = { x = 0, y = 0, vlak = 1 } } } }
sorter.regel(storage.s, "7", "iron-plate", "normal", 10, 20)
sorter.voorraad(storage.s, "7", "iron-plate", "normal", 0)

local menu = require("gui.menu")
local speler = { index = 1, gui = { screen = element({ type = "root" }) }, print = function(t) verzamel(t) end }
game.get_player = function() return speler end

local aantal = 0
for _, tab in ipairs(menu.TABS) do
  menu.open(speler, tab)
  assert(speler.gui.screen["rws_menu"], tab .. ": geen venster")
  aantal = aantal + 1
end

-- Elke knop op elk tabblad moet klikbaar zijn zonder fout.
speler.clear_cursor = function() return true end
speler.cursor_stack = { set_stack = function() return true end }
for _, tab in ipairs(menu.TABS) do
  menu.open(speler, tab)
  for _, e in ipairs(alle(speler.gui.screen["rws_menu"])) do
    if e.valid and e.type and e.type:match("button") and e.tags.rws then
      if e.tags.rws ~= "toon" and e.tags.rws ~= "sluit" then menu.klik(speler, e) end
      if not speler.gui.screen["rws_menu"] then menu.open(speler, tab) end
    end
  end
  aantal = aantal + 1
end

-- De vinkjes voor stroom en ecostand worden bewaard.
menu.open(speler, "instellingen")
local velden, bewaar
for _, e in ipairs(alle(speler.gui.screen["rws_menu"])) do
  if e.valid and e.name == "velden" then velden = e end
  if e.valid and e.tags.rws == "bewaar_instellingen" then bewaar = e end
end
assert(velden.stroom and velden.eco, "vinkjes ontbreken")
velden.stroom.state, velden.eco.state = true, false
menu.klik(speler, bewaar)
assert(storage.stroom == true and storage.eco == false, "vinkjes niet bewaard")
aantal = aantal + 1

-- Alle gebruikte teksten bestaan in beide talen.
local CODES = { "geen_aanbod", "uitgang_vol", "stapel_weg", "ring_open", "toestel_weg", "geen_reject", "reject_vol", "geen_stroom" }
for _, c in ipairs(CODES) do sleutels["storing_" .. c] = true end
for _, r in ipairs({ "geen_kring", "band", "kist", "arm", "splitter", "minimum-maximum" }) do sleutels["reden_" .. r] = true end
for _, taal in ipairs({ "nl", "en" }) do
  local tekst = assert(io.open("mod/rungworks-sortline/locale/" .. taal .. "/rws.cfg")):read("*a")
  local heeft = {}
  local groep
  for regel in tekst:gmatch("[^\n]+") do
    groep = regel:match("^%[(.-)%]") or groep
    local k = regel:match("^([^%[=]+)=")
    if k and groep == "rungworks-sortline" then heeft[k] = true end
  end
  for k in pairs(sleutels) do assert(heeft[k], taal .. " mist tekst: " .. k) end
  aantal = aantal + 1
end
print(aantal .. " GUI-tests geslaagd")
