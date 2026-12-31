package.path = "mod/rungworks-logistiek/?.lua;" .. package.path
local P = require("core.plan")
local n = 0
local function test(naam, f) local ok, fout = pcall(f); if not ok then error(naam .. ": " .. tostring(fout), 0) end; n = n + 1 end
local function is(a, b) if a ~= b then error("verwacht " .. tostring(b) .. ", kreeg " .. tostring(a), 2) end end

local function tekort(extra)
  local t = { doel = "7", item = "wood", aantal = 100, route = true }
  for k, v in pairs(extra or {}) do t[k] = v end
  return { t }
end

test("een nieuw tekort wacht een ronde en wordt dan besteld", function()
  local r, geheugen = P.beslis(tekort(), {}, {})
  is(r[1].stand, "wacht")
  r = P.beslis(tekort(), {}, geheugen)
  is(r[1].stand, "bestel"); is(r[1].aantal, 100)
end)
test("loopt er al een bestelling, dan komt er geen tweede", function()
  local orders = { { doel = "7", item = "wood", kwaliteit = "normal", aantal = 40, geleverd = 10 } }
  local r, geheugen = P.beslis(tekort(), orders, { ["7|wood"] = true })
  is(r[1].stand, "onderweg"); is(r[1].aantal, 30); is(geheugen["7|wood"], nil)
end)
test("een bestelling voor een andere kist of kwaliteit telt niet mee", function()
  local orders = { { doel = "8", item = "wood", aantal = 5, geleverd = 0 },
    { doel = "7", item = "wood", kwaliteit = "rare", aantal = 5, geleverd = 0 } }
  local r = P.beslis(tekort(), orders, { ["7|wood"] = true })
  is(r[1].stand, "bestel")
end)
test("zonder uitgang op de ring is er geen route", function()
  local r, geheugen = P.beslis(tekort({ route = false }), {}, { ["7|wood"] = true })
  is(r[1].stand, "geen_route"); is(next(geheugen), nil)
end)
test("staat automatisch bestellen uit, dan wordt er niets besteld", function()
  local r = P.beslis(tekort(), {}, { ["7|wood"] = true }, false)
  is(r[1].stand, "uit")
end)
print(n .. " tests geslaagd")
