-- Tests voor de sorterlogica. Draaien: lua tests/sorter_test.lua (vanuit de hoofdmap).
package.path = "mod/rungworks-sortline/?.lua;" .. package.path
local sorter = require("core.sorter")

local aantal = 0
local function test(naam, f)
  local ok, fout = pcall(f)
  assert(ok, naam .. ": " .. tostring(fout))
  aantal = aantal + 1
end
local function is(a, b) assert(a == b, "verwacht " .. tostring(b) .. ", kreeg " .. tostring(a)) end

local function maak(opties)
  local s = sorter.nieuw(opties)
  sorter.module(s, "A"); sorter.module(s, "B")
  return s
end
local function order(doel, n, prio, item, kwaliteit)
  return { doel = doel, item = item or "ijzer", kwaliteit = kwaliteit, aantal = n, prioriteit = prio }
end
local vol = { ijzer = 1000 }
-- Neemt de volgende lading en zet ze op de ring als stapel `id`.
local function zet(s, id, stock, max)
  local l = sorter.volgende(s, stock or vol, max or 4)
  if l then sorter.op_ring(s, id, l) end
  return l
end

test("laadt precies wat gevraagd is", function()
  local s = maak()
  sorter.bestel(s, order("A", 6))
  is(zet(s, 1).aantal, 4)
  is(zet(s, 2).aantal, 2)
  is(zet(s, 3), nil)
end)

test("hoogste prioriteit eerst, dan de oudste", function()
  local s = maak()
  sorter.bestel(s, order("A", 4, 1))
  sorter.bestel(s, order("B", 4, 5))
  is(zet(s, 1).doel, "B")
  is(zet(s, 2).doel, "A")
end)

test("ring vol: niets nieuws", function()
  local s = maak({ maxOpRing = 6 })
  sorter.bestel(s, order("A", 20))
  is(zet(s, 1).aantal, 4)
  is(zet(s, 2).aantal, 2)
  is(zet(s, 3), nil)
  sorter.bij_afslag(s, 1, "A")
  is(zet(s, 4).aantal, 4)
end)

test("alleen de eigen afslag voert af", function()
  local s = maak()
  local o = sorter.bestel(s, order("B", 4))
  zet(s, 1)
  is(sorter.bij_afslag(s, 1, "A"), "door")
  is(sorter.bij_afslag(s, 1, "B"), "afvoeren")
  is(sorter.order(s, o), nil) -- volledig geleverd
end)

test("dichte module: stapel rijdt door en gaat terug naar de stock", function()
  local s = maak()
  local o = sorter.bestel(s, order("A", 4))
  zet(s, 1)
  sorter.zet_open(s, "A", false)
  is(sorter.bij_afslag(s, 1, "A"), "door")
  sorter.einde_ring(s, 1, true); sorter.einde_ring(s, 1, true) -- eerst nog rondes
  is(sorter.einde_ring(s, 1, true), "stock")
  is(sorter.order(s, o).onderweg, 0)
  is(zet(s, 2), nil) -- niets laden voor een dichte module
  sorter.zet_open(s, "A", true)
  is(zet(s, 3).aantal, 4)
end)

test("kan niet naar de stock: reject, en die gaat eerst", function()
  local s = maak()
  sorter.bestel(s, order("A", 4))
  zet(s, 1)
  sorter.zet_open(s, "A", false)
  sorter.einde_ring(s, 1, false); sorter.einde_ring(s, 1, false) -- eerst nog rondes
  is(sorter.einde_ring(s, 1, false), "reject")
  is(sorter.in_reject(s, "ijzer"), 4)
  sorter.bestel(s, order("B", 6))
  local l = zet(s, 2)
  is(l.bron, "reject"); is(l.aantal, 4)
  l = zet(s, 3)
  is(l.bron, "stock"); is(l.aantal, 2)
  is(sorter.in_reject(s, "ijzer"), 0)
end)

test("open module: stapel mag nog een ronde, maar niet eindeloos", function()
  local s = maak({ maxRondes = 2 })
  sorter.bestel(s, order("A", 4))
  zet(s, 1)
  is(sorter.einde_ring(s, 1, true), "rond")
  is(sorter.einde_ring(s, 1, true), "stock")
end)

test("kwaliteit wordt apart geteld", function()
  local s = maak()
  sorter.bestel(s, order("A", 4, 0, "ijzer", "rare"))
  is(zet(s, 1), nil) -- alleen gewone ijzer in de stock
  is(zet(s, 2, { ["ijzer/rare"] = 10 }).kwaliteit, "rare")
end)

test("stock bepaalt hoeveel er geladen wordt", function()
  local s = maak()
  sorter.bestel(s, order("A", 4))
  is(zet(s, 1, { ijzer = 3 }).aantal, 3)
  is(zet(s, 2, { ijzer = 0 }), nil)
end)

test("verdwenen stapel wordt opnieuw besteld", function()
  local s = maak()
  local o = sorter.bestel(s, order("A", 4))
  zet(s, 1)
  sorter.weg(s, 1)
  is(sorter.order(s, o).onderweg, 0)
  is(zet(s, 2).aantal, 4)
end)

test("bedorven stapel: reject, niet herbruikbaar, opnieuw besteld", function()
  local s = maak()
  sorter.bestel(s, order("A", 4))
  zet(s, 1)
  is(sorter.bedorven(s, 1), "reject")
  is(sorter.in_reject(s, "ijzer"), 0)
  is(zet(s, 2).aantal, 4)
end)

test("onbekende stapel gaat naar reject", function()
  local s = maak()
  is(sorter.bij_afslag(s, 99, "A"), "door")
  is(sorter.einde_ring(s, 99, true), "reject")
end)

test("onder het minimum wordt tot het maximum besteld", function()
  local s = maak()
  assert(sorter.regel(s, "A", "ijzer", nil, 100, 300))
  is(sorter.voorraad(s, "A", "ijzer", nil, 100), nil)
  local id = sorter.voorraad(s, "A", "ijzer", nil, 99)
  is(sorter.order(s, id).aantal, 201)
  is(sorter.voorraad(s, "A", "ijzer", nil, 99), nil)
end)

test("een regel met min boven max of nul wordt geweigerd", function()
  local s = maak()
  local ok, reden = sorter.regel(s, "A", "ijzer", nil, 300, 100)
  is(ok, false); is(type(reden), "string")
  is((sorter.regel(s, "A", "ijzer", nil, 0, 100)), false)
end)

test("een buurstapel van hetzelfde product telt voor de bestelling", function()
  local s = maak()
  sorter.bestel(s, order("A", 4))
  sorter.invoer(s, 7, "ijzer", nil, 4)
  is(sorter.wil(s, 7, "A"), true)
  is(sorter.wil(s, 7, "B"), false)
  is(sorter.bij_afslag(s, 7, "A"), "afvoeren")
  is(#s.orders, 0); is(s.opRing, 0)
end)

test("een stapel zonder vraag rijdt drie rondes en gaat dan weg", function()
  local s = maak()
  sorter.invoer(s, 1, "ijzer", nil, 4)
  is(sorter.einde_ring(s, 1, true), "rond")
  is(sorter.einde_ring(s, 1, true), "rond")
  is(sorter.einde_ring(s, 1, true), "stock")
  sorter.invoer(s, 2, "ijzer", nil, 4)
  sorter.einde_ring(s, 2, false); sorter.einde_ring(s, 2, false)
  is(sorter.einde_ring(s, 2, false), "reject")
  is(sorter.in_reject(s, "ijzer"), 4)
end)

test("een latere bestelling kan een wachtende stapel claimen", function()
  local s = maak()
  sorter.invoer(s, 1, "ijzer", nil, 4)
  is(sorter.einde_ring(s, 1, true), "rond")
  sorter.bestel(s, order("B", 4))
  is(sorter.bij_afslag(s, 1, "B"), "afvoeren")
end)

test("een andere kwaliteit telt niet", function()
  local s = maak()
  sorter.bestel(s, order("A", 4, 0, "ijzer", "rare"))
  sorter.invoer(s, 1, "ijzer", nil, 4)
  is(sorter.bij_afslag(s, 1, "A"), "door")
end)

test("een gewiste regel bestelt niet meer en trekt de openstaande bestelling in", function()
  local s = maak()
  sorter.regel(s, "A", "ijzer", nil, 10, 20)
  sorter.voorraad(s, "A", "ijzer", nil, 0)
  sorter.wis_regel(s, "A", "ijzer", nil)
  is(#s.orders, 0)
  is(sorter.voorraad(s, "A", "ijzer", nil, 0), nil)
end)

print(aantal .. " tests geslaagd")
