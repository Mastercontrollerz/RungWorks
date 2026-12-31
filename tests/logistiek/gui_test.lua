-- Bouwt elk tabblad met een nagebootste GUI. Vangt Lua-fouten en ontbrekende teksten, niet het uiterlijk.
package.path = "mod/rungworks-logistiek/?.lua;" .. package.path

local sleutels = {}
local function verzamel(c)
  if type(c) ~= "table" then return end
  if type(c[1]) == "string" and c[1]:match("^rungworks%-logistiek%.") then sleutels[c[1]:sub(#"rungworks-logistiek." + 1)] = true end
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

local m = { valid = true, unit_number = 7 }
storage = { automatisch = true, geheugen = {}, regels = { { doel = "7", item = "wood", aantal = 5, stand = "onderweg", magazijn = m } } }
local storingen = { { code = "geen_aanbod" } }
remote = { interfaces = { ["rungworks-sortline"] = {} }, call = function(i, f)
  if f == "status" and i == "rungworks-sortline" then return { orders = { { doel = "9", item = "wood", aantal = 5, geleverd = 1 } }, storingen = storingen } end
  if f == "magazijnen" then return {} end
end }
game.connected_players = {}
local menu = require("gui.menu")
local speler = { index = 1, gui = { screen = element({ type = "root" }) } }
local aantal = 0
for _, met_sorter in ipairs({ true, false }) do
  remote.interfaces["rungworks-sortline"] = met_sorter and {} or nil
  for _, tab in ipairs(menu.TABS) do
    menu.open(speler, tab)
    for _, e in ipairs(alle(speler.gui.screen["rwl_menu"])) do
      if e.valid and e.type == "button" and e.tags.rwl ~= "sluit" then
        menu.klik(speler, e)
        menu.open(speler, tab)
      end
    end
    menu.ververs(speler)
    aantal = aantal + 1
  end
end
for _, k in ipairs({ "stand_wacht", "stand_onderweg", "stand_geen_route", "stand_uit", "automatisch_uit", "geen_tekorten", "geen_bestellingen", "geen_storingen" }) do sleutels[k] = true end
for _, taal in ipairs({ "nl", "en" }) do
  local tekst = assert(io.open("mod/rungworks-logistiek/locale/" .. taal .. "/rwl.cfg")):read("*a")
  local heeft, groep = {}, nil
  for regel in tekst:gmatch("[^\n]+") do
    groep = regel:match("^%[(.-)%]") or groep
    local k = regel:match("^([^%[=]+)=")
    if k and groep == "rungworks-logistiek" then heeft[k] = true end
  end
  for k in pairs(sleutels) do assert(heeft[k], taal .. " mist tekst: " .. k) end
end
print(aantal .. " GUI-tests geslaagd")
