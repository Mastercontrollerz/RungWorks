-- Tests voor de verdeellogica. Draaien: lua tests/verdeling_test.lua (vanuit de hoofdmap).
package.path = "mod/rungworks/?.lua;" .. package.path
local verdeling = require("core.verdeling")

local aantal = 0
local function test(naam, f)
  local ok, fout = pcall(f)
  assert(ok, naam .. ": " .. tostring(fout))
  aantal = aantal + 1
end
local function is(a, b) assert(a == b, "verwacht " .. tostring(b) .. ", kreeg " .. tostring(a)) end

local function maak(gewichtA, gewichtB)
  local s = verdeling.nieuw({ blok = 20 })
  verdeling.module(s, "A", { doel = 100, min = 20, gewicht = gewichtA })
  verdeling.module(s, "B", { doel = 100, min = 20, gewicht = gewichtB })
  return s
end

test("bestelt pas onder de ondergrens", function()
  local s = maak()
  verdeling.voorraad(s, "A", 99)
  is(verdeling.open(s, "A"), 0)
  verdeling.voorraad(s, "A", 19)
  is(verdeling.open(s, "A"), 81)
end)

test("wat onderweg is wordt niet opnieuw besteld", function()
  local s = maak()
  verdeling.voorraad(s, "A", 0)
  local b = verdeling.volgend_blok(s, 1000)
  is(b.aantal, 20)
  verdeling.voorraad(s, "A", 0)
  is(verdeling.open(s, "A"), 80)
end)

test("blokken om de beurt, ook als A blijft vragen", function()
  local s = maak()
  verdeling.voorraad(s, "A", 0); verdeling.voorraad(s, "B", 0)
  local volgorde = ""
  for _ = 1, 6 do
    local b = verdeling.volgend_blok(s, 20)
    volgorde = volgorde .. b.doel
    verdeling.ontvangen(s, b.id, 20)
    verdeling.voorraad(s, "A", 0) -- A verbruikt meteen alles
  end
  is(volgorde, "ABABAB")
end)

test("gewicht geeft meer blokken per beurt", function()
  local s = maak(2, 1)
  verdeling.voorraad(s, "A", 0); verdeling.voorraad(s, "B", 0)
  local volgorde = ""
  for _ = 1, 6 do volgorde = volgorde .. verdeling.volgend_blok(s, 20).doel end
  is(volgorde, "AABAAB")
end)

test("niets te leveren geeft niets", function()
  local s = maak()
  is(verdeling.volgend_blok(s, 100), nil)
  verdeling.voorraad(s, "A", 0)
  is(verdeling.volgend_blok(s, 0), nil)
end)

test("arm staat alleen aan voor het eigen blok", function()
  local s = maak()
  verdeling.voorraad(s, "A", 0); verdeling.voorraad(s, "B", 0)
  local a, b = verdeling.volgend_blok(s, 100), verdeling.volgend_blok(s, 100)
  verdeling.stapel(s, 1, a.id); verdeling.stapel(s, 2, b.id)
  is(verdeling.arm_mag(s, "A", { 1 }), true)
  is(verdeling.arm_mag(s, "A", { 2 }), false)
  is(verdeling.arm_mag(s, "A", { 1, 2 }), false) -- op de grens van twee blokken: uit
  is(verdeling.arm_mag(s, "A", { 99 }), false)   -- onbekende stapel: uit
  is(verdeling.arm_mag(s, "A", {}), false)
  is(verdeling.arm_mag(s, "B", { 2 }), true)
end)

test("ontvangen sluit het blok", function()
  local s = maak()
  verdeling.voorraad(s, "A", 0)
  local b = verdeling.volgend_blok(s, 100)
  verdeling.stapel(s, 7, b.id)
  verdeling.ontvangen(s, b.id, 12)
  is(verdeling.arm_mag(s, "A", { 7 }), true)
  verdeling.ontvangen(s, b.id, 8)
  is(s.blokken[b.id], nil)
  is(s.stapels[7], nil)
  is(verdeling.open(s, "A"), 80)
end)

print(aantal .. " tests geslaagd")
