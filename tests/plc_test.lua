-- Tests voor de rekenkern. Draaien: lua tests/plc_test.lua (vanuit de hoofdmap).
package.path = "mod/rungworks/?.lua;" .. package.path
local plc = require("core.plc")

local aantal = 0
local function test(naam, f)
  local ok, fout = pcall(f)
  assert(ok, naam .. ": " .. tostring(fout))
  aantal = aantal + 1
end
local function is(a, b) assert(a == b, "verwacht " .. tostring(b) .. ", kreeg " .. tostring(a)) end

local function no(a) return { soort = "no", adres = a } end
local function nc(a) return { soort = "nc", adres = a } end
local function spoel(a) return { soort = "spoel", adres = a } end
local function net(rijen, verticaal) return { rijen = rijen, verticaal = verticaal } end
local function run(...) local s = plc.nieuw(); plc.start(s); return s, { netwerken = { ... } } end

test("maakcontact stuurt spoel", function()
  local s, p = run(net({ { no("I0.0"), spoel("Q0.0") } }))
  is(plc.scan(s, p, {}, 0)["Q0.0"], false)
  is(plc.scan(s, p, { ["I0.0"] = true }, 1)["Q0.0"], true)
  is(plc.scan(s, p, {}, 2)["Q0.0"], false)
end)

test("verbreekcontact", function()
  local s, p = run(net({ { nc("I0.0"), spoel("Q0.0") } }))
  is(plc.scan(s, p, {}, 0)["Q0.0"], true)
  is(plc.scan(s, p, { ["I0.0"] = true }, 1)["Q0.0"], false)
end)

test("parallelle tak met zelfhouding", function()
  -- (I0.0 OF Q0.0) EN NIET I0.1
  local s, p = run(net({ { no("I0.0"), nc("I0.1"), spoel("Q0.0") }, { no("Q0.0") } }, { { rij = 1, kol = 1 } }))
  is(plc.scan(s, p, { ["I0.0"] = true }, 0)["Q0.0"], true)
  is(plc.scan(s, p, {}, 1)["Q0.0"], true)
  is(plc.scan(s, p, { ["I0.1"] = true }, 2)["Q0.0"], false)
  is(plc.scan(s, p, {}, 3)["Q0.0"], false)
end)

test("zonder verticale verbinding geen parallel", function()
  local s, p = run(net({ { { soort = "draad" }, spoel("Q0.0") }, { no("I0.0") } }))
  is(plc.scan(s, p, {}, 0)["Q0.0"], true)
  local s2, p2 = run(net({ { no("I0.1"), spoel("Q0.0") }, { no("I0.0") } }))
  is(plc.scan(s2, p2, { ["I0.0"] = true }, 0)["Q0.0"], false)
end)

test("leeg vakje onderbreekt", function()
  local s, p = run(net({ { no("I0.0"), nil, spoel("Q0.0") } }))
  is(plc.scan(s, p, { ["I0.0"] = true }, 0)["Q0.0"], false)
end)

test("set en reset onthouden", function()
  local s, p = run(net({ { no("I0.0"), { soort = "set", adres = "M0.0" } } }),
    net({ { no("I0.1"), { soort = "reset", adres = "M0.0" } } }),
    net({ { no("M0.0"), spoel("Q0.0") } }))
  is(plc.scan(s, p, { ["I0.0"] = true }, 0)["Q0.0"], true)
  is(plc.scan(s, p, {}, 1)["Q0.0"], true)
  is(plc.scan(s, p, { ["I0.1"] = true }, 2)["Q0.0"], false)
end)

test("TON schakelt na de ingestelde tijd en begint opnieuw", function()
  local s, p = run(net({ { no("I0.0"), { soort = "ton", naam = "T1", pt = 60 }, spoel("Q0.0") } }))
  local aan = { ["I0.0"] = true }
  is(plc.scan(s, p, aan, 100)["Q0.0"], false)
  is(plc.scan(s, p, aan, 159)["Q0.0"], false)
  local q, status = plc.scan(s, p, aan, 160)
  is(q["Q0.0"], true); is(status.timers.T1.et, 60)
  is(plc.scan(s, p, {}, 161)["Q0.0"], false)
  is(plc.scan(s, p, aan, 162)["Q0.0"], false)
end)

test("STOP zet uitgangen uit en wist timers", function()
  local s, p = run(net({ { nc("I0.0"), { soort = "ton", naam = "T1", pt = 10 }, spoel("Q0.0") } }))
  plc.scan(s, p, {}, 0)
  is(plc.scan(s, p, {}, 10)["Q0.0"], true)
  plc.stop(s)
  is(plc.scan(s, p, {}, 11)["Q0.0"], false)
  plc.start(s)
  is(plc.scan(s, p, {}, 12)["Q0.0"], false)
end)

test("status per vakje voor live oplichten", function()
  local s, p = run(net({ { no("I0.0"), no("I0.1"), spoel("Q0.0") } }))
  local _, status = plc.scan(s, p, { ["I0.0"] = true }, 0)
  is(status.netwerken[1][1][1], true)
  is(status.netwerken[1][1][2], false)
  is(status.netwerken[1][1][3], false)
end)

test("controle vindt fouten", function()
  local fouten = plc.controleer({ netwerken = {
    net({ { no("I64.0"), spoel("I0.0") } }),
    net({ { { soort = "ton", naam = "T1", pt = 1 }, spoel("Q0.8") } }),
    net({ { { soort = "ton", naam = "T1", pt = -1 }, { soort = "vreemd" }, no("M0.0") } }),
  } })
  is(#fouten, 6)
end)

test("goed programma geeft geen fouten", function()
  is(#plc.controleer({ netwerken = { net({ { no("I0.0"), spoel("Q63.7") } }) } }), 0)
end)

test("MOVE zet een woord over, los van het bitgeheugen", function()
  local s, p = run(net({ { no("I0.0"), { soort = "move", bron = "IW0", adres = "MW0" } } }),
    net({ { { soort = "draad" }, { soort = "move", bron = "MW0", adres = "QW4" } } }))
  local q = plc.scan(s, p, { ["I0.0"] = true, IW0 = 100000 }, 0)
  is(q.QW4, 100000); is(s.mw.MW0, 100000); is(s.m["M0.0"], nil)
  is(plc.scan(s, p, { IW0 = 5 }, 1).QW4, 100000)
end)

test("vergelijken als contact", function()
  local s, p = run(net({ { { soort = "cmp", a = "IW0", op = "<", b = 500 }, spoel("Q0.0") } }))
  is(plc.scan(s, p, { IW0 = 499 }, 0)["Q0.0"], true)
  is(plc.scan(s, p, { IW0 = 500 }, 1)["Q0.0"], false)
  is(plc.scan(s, p, {}, 2)["Q0.0"], true)
end)

test("woorden blijven binnen 32 bit", function()
  local s, p = run(net({ { { soort = "move", bron = 3000000000, adres = "MW0" } } }),
    net({ { { soort = "move", bron = -3000000000, adres = "MW1" } } }))
  plc.scan(s, p, {}, 0)
  is(s.mw.MW0, 2147483647); is(s.mw.MW1, -2147483648)
end)

test("een fout zet de PLC in STOP in plaats van het spel te laten crashen", function()
  local s, p = run(net({ { no("I0.0"), spoel("Q0.0") } }))
  is(plc.scan(s, p, { ["I0.0"] = true }, 0)["Q0.0"], true)
  local q, status = plc.scan(s, { netwerken = { net({ { { soort = "no" }, spoel("Q0.0") } }) } }, {}, 1)
  assert(status.fout, "geen foutmelding")
  is(s.run, false); is(q["Q0.0"], false)
end)

test("controle van woordelementen", function()
  local f = plc.controleer({ netwerken = { net({ { { soort = "move", bron = "XW1", adres = "IW0" } } }),
    net({ { { soort = "cmp", a = "MW0", op = "??", b = 1 }, spoel("Q0.0") } }) } })
  is(#f, 3)
end)

print(aantal .. " tests geslaagd")
