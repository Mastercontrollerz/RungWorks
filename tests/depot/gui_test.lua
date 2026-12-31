-- Bouwt elk tabblad met een nagebootste GUI en klikt de knoppen. Vangt Lua-fouten en ontbrekende teksten, niet het uiterlijk.
package.path = "mod/rungworks-depot/?.lua;" .. package.path

local sleutels = {}
local function verzamel(c)
  if type(c) ~= "table" then return end
  if type(c[1]) == "string" and c[1]:match("^rungworks%-depot%.") then sleutels[c[1]:sub(#"rungworks-depot." + 1)] = true end
  for _, v in pairs(c) do verzamel(v) end
end

local function element(d, ouder)
  local e = { valid = true, kinderen = {}, tags = d.tags or {}, name = d.name, type = d.type, style = {}, text = d.text,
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


defines = { direction = { north = 0, east = 4, south = 8, west = 12 }, inventory = { chest = 1 } }
game = { tick = 1000 }

local V = require("core.voorraad")
local kist = { valid = true, unit_number = 7, name = "rungworks-depot-magazijn",
  get_inventory = function() return { get_contents = function() return { { name = "wood", quality = "normal", count = 120 } } end } end }
storage = { gui = {}, depots = { [7] = { entity = kist, staand = false, d = V.nieuw(), poorten = {}, gemeld = {} } } }

local depot = require("spel.depot")
local gesteld = {}
depot.stel_poort = function(_, poort, modus, item, kwaliteit)
  local ok, reden = V.stel(storage.depots[7].d, poort, modus, item, kwaliteit)
  if ok then gesteld[#gesteld + 1] = poort end
  return ok, reden
end
depot.bestel = function(_, item, aantal, banden, kwaliteit) return V.bestel(storage.depots[7].d, item, kwaliteit, aantal, banden) end

local menu = require("gui.menu")
local gezegd = {}
local speler = { index = 1, gui = { screen = element({ type = "root" }) }, print = function(t) verzamel(t); gezegd[#gezegd + 1] = t end }

local function venster() return speler.gui.screen["rwd_menu"] end
local function zoek(past)
  for _, e in ipairs(alle(venster())) do if e.valid and past(e) then return e end end
end
local function klik(actie, extra)
  local e = assert(zoek(function(e)
    if e.tags.rwd ~= actie then return false end
    for k, v in pairs(extra or {}) do if e.tags[k] ~= v then return false end end
    return true
  end), "geen knop " .. actie)
  menu.klik(speler, e)
end
local function veld(naam) return assert(zoek(function(e) return e.name == naam end), "geen veld " .. naam) end

local d = storage.depots[7].d
menu.geopend(speler, kist)
assert(venster(), "openen van het magazijn geeft geen venster")
for _, tab in ipairs(menu.TABS) do klik("tab", { tab = tab }) end

-- aansluitingen: kiezen, hele zijde, toepassen
klik("tab", { tab = "aansluitingen" })
klik("kies", { poort = "a3" }); klik("kies", { poort = "b5" })
klik("zet", { modus = "in" })
assert(d.poorten.a3.modus == "in" and d.poorten.b5.modus == "in" and #gesteld == 2, "modus niet toegepast op de keuze")
klik("kies_niets"); klik("kies_zijde", { zijde = "b" })
klik("zet", { modus = "bestelling" })
assert(d.poorten.b24.modus == "bestelling" and d.poorten.a3.modus == "in", "hele zijde")
klik("kies_niets"); klik("kies", { poort = "a1" })
klik("zet", { modus = "uit_product" })
assert(d.poorten.a1 == nil and #gezegd == 1, "zonder product moet er een melding komen")
veld("product").elem_value = { name = "wood", quality = "normal" }
klik("zet", { modus = "uit_product" })
assert(d.poorten.a1.item == "wood", "product niet overgenomen")
klik("zet", { modus = "uit" })
assert(d.poorten.a1 == nil, "uitzetten")

-- voorraad: grens bewaren en wissen
klik("tab", { tab = "voorraad" })
veld("item").elem_value = { name = "wood", quality = "normal" }
veld("min").text, veld("max").text = "200", "500"
klik("bewaar_grens")
assert(d.grenzen.wood.max == 500, "grens niet bewaard")
menu.ververs(speler)
klik("wis_grens", { item = "wood" })
assert(d.grenzen.wood == nil, "grens niet gewist")

-- bestellen en annuleren
klik("tab", { tab = "bestellingen" })
veld("item").elem_value = { name = "wood", quality = "normal" }
veld("aantal").text, veld("banden").text = "200", "6"
klik("bestel")
assert(d.orders[1].aantal == 200 and d.orders[1].banden == 6, "niet besteld")
klik("annuleer", { order = d.orders[1].id })
assert(#d.orders == 0, "niet geannuleerd")

-- gewoon de kist openen kan ook
-- Het spel meldt "geopend" soms meteen tijdens de toewijzing aan speler.opened.
setmetatable(speler, { __newindex = function(s, k, v)
  rawset(s, k, v)
  if k == "opened" and v == kist then menu.geopend(s, kist) end
end })
rawset(speler, "opened", nil)
klik("open_kist")
assert(not venster() and speler.opened == kist, "kist niet geopend")
menu.geopend(speler, kist)
assert(venster(), "de volgende klik moet weer ons venster tonen")

-- Alle gebruikte teksten bestaan in beide talen.
for _, r in ipairs({ "product", "minimum-maximum", "keuze", "bestelling" }) do sleutels["reden_" .. r] = true end
for _, taal in ipairs({ "nl", "en" }) do
  local tekst = assert(io.open("mod/rungworks-depot/locale/" .. taal .. "/rwd.cfg")):read("*a")
  local heeft, sectie = {}, ""
  for regel in tekst:gmatch("[^\n]+") do
    sectie = regel:match("^%[(.-)%]$") or sectie
    local k = regel:match("^([%w_%-]+)=")
    if k then heeft[sectie .. "." .. k] = true end
  end
  for k in pairs(sleutels) do assert(heeft["rungworks-depot." .. k], taal .. " mist tekst: " .. k) end
  for _, naam in ipairs({ "rungworks-depot-magazijn", "rungworks-depot-magazijn-staand" }) do
    assert(heeft["entity-name." .. naam] and heeft["item-name." .. naam], taal .. " mist de naam van " .. naam)
  end
end
print("GUI-test geslaagd")
