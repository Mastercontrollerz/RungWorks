-- RungWorks rekenkern: voert een ladderprogramma uit. Pure Lua, zonder spel-API, en deterministisch.
--
-- Programma: { netwerken = { { rijen = { {cel, cel, ...}, ... }, verticaal = { {rij=1, kol=1}, ... } } } }
-- Een verticale verbinding verbindt rij en rij+1 rechts van kolom kol.
-- Cel: { soort = "no"|"nc"|"draad"|"spoel"|"set"|"reset"|"ton", adres = "I0.0", naam = "T1", pt = ticks }
-- Een leeg vakje geleidt niet.

local plc = {}

local SPOELEN = { spoel = true, set = true, reset = true }
local CONTACTEN = { no = true, nc = true }

local function geldig_adres(a)
  if type(a) ~= "string" then return nil end
  local gebied, byte, bit = a:match("^([IQM])(%d+)%.(%d)$")
  if not gebied or tonumber(byte) > 63 or tonumber(bit) > 7 then return nil end
  return gebied
end

local function breedte(netwerk)
  local max = 0
  for _, rij in pairs(netwerk.rijen) do
    for kol in pairs(rij) do if kol > max then max = kol end end
  end
  return max
end

function plc.controleer(programma)
  local fouten, timers = {}, {}
  for n, netwerk in ipairs(programma.netwerken) do
    local b = breedte(netwerk)
    for r = 1, #netwerk.rijen do
      for k = 1, b do
        local cel = netwerk.rijen[r][k]
        if cel then
          local function fout(tekst) fouten[#fouten + 1] = { netwerk = n, rij = r, kol = k, tekst = tekst } end
          local s = cel.soort
          if CONTACTEN[s] or SPOELEN[s] then
            local gebied = geldig_adres(cel.adres)
            if not gebied then fout("ongeldig adres")
            elseif SPOELEN[s] and gebied == "I" then fout("een ingang kan niet geschreven worden") end
            if SPOELEN[s] and k ~= b then fout("een spoel hoort helemaal rechts") end
          elseif s == "ton" then
            if not cel.naam or timers[cel.naam] then fout("elke timer heeft een eigen naam nodig") end
            if cel.naam then timers[cel.naam] = true end
            if type(cel.pt) ~= "number" or cel.pt < 0 then fout("ongeldige tijd") end
          elseif s ~= "draad" then
            fout("onbekend element")
          end
        end
      end
    end
  end
  return fouten
end

function plc.nieuw()
  return { run = false, m = {}, q = {}, timers = {} }
end

function plc.start(staat)
  staat.run = true
end

function plc.stop(staat)
  staat.run = false
  staat.q = {}
  staat.timers = {}
end

local function lees(staat, ingangen, adres)
  local gebied = adres:sub(1, 1)
  if gebied == "I" then return ingangen[adres] == true end
  if gebied == "Q" then return staat.q[adres] == true end
  return staat.m[adres] == true
end

local function schrijf(staat, adres, waarde)
  local doel = adres:sub(1, 1) == "Q" and staat.q or staat.m
  doel[adres] = waarde
end

local function timer(staat, cel, stroom, nu)
  local t = staat.timers[cel.naam]
  if not t then t = { et = 0, q = false }; staat.timers[cel.naam] = t end
  if stroom then
    t.start = t.start or nu
    t.et = math.min(nu - t.start, cel.pt)
    t.q = t.et >= cel.pt
  else
    t.start, t.et, t.q = nil, 0, false
  end
  return t.q
end

-- Verbonden rijen delen hun stroom.
local function verbind(netwerk, kol, knoop, aantal)
  local verbonden = {}
  for _, v in ipairs(netwerk.verticaal or {}) do
    if v.kol == kol then verbonden[v.rij] = true end
  end
  local r = 1
  while r <= aantal do
    local einde, stroom = r, knoop[r]
    while verbonden[einde] and einde < aantal do
      einde = einde + 1
      stroom = stroom or knoop[einde]
    end
    for i = r, einde do knoop[i] = stroom end
    r = einde + 1
  end
end

local function voer_uit(staat, netwerk, ingangen, nu)
  local aantal, b = #netwerk.rijen, breedte(netwerk)
  local knoop, status = {}, {}
  for r = 1, aantal do knoop[r], status[r] = true, {} end
  for k = 1, b do
    local uit = {}
    for r = 1, aantal do
      local cel = netwerk.rijen[r][k]
      local door = false
      if cel then
        local s, stroom = cel.soort, knoop[r]
        if s == "draad" then door = stroom
        elseif s == "no" then door = stroom and lees(staat, ingangen, cel.adres)
        elseif s == "nc" then door = stroom and not lees(staat, ingangen, cel.adres)
        elseif s == "ton" then door = timer(staat, cel, stroom, nu)
        elseif s == "spoel" then schrijf(staat, cel.adres, stroom); door = stroom
        elseif s == "set" then if stroom then schrijf(staat, cel.adres, true) end; door = stroom
        elseif s == "reset" then if stroom then schrijf(staat, cel.adres, false) end; door = stroom
        end
      end
      uit[r], status[r][k] = door, door
    end
    verbind(netwerk, k, uit, aantal)
    knoop = uit
  end
  return status
end

-- Eén scan. ingangen = { ["I0.0"] = true }, nu = speltijd in ticks.
-- Geeft de uitgangen en de status (per netwerk, rij, kolom: komt er stroom uit het vakje).
function plc.scan(staat, programma, ingangen, nu)
  local status = { netwerken = {}, timers = staat.timers }
  if staat.run then
    for n, netwerk in ipairs(programma.netwerken) do
      status.netwerken[n] = voer_uit(staat, netwerk, ingangen, nu)
    end
  end
  local uitgangen = {}
  for _, netwerk in ipairs(programma.netwerken) do
    for _, rij in ipairs(netwerk.rijen) do
      for _, cel in pairs(rij) do
        if cel.adres and SPOELEN[cel.soort] and cel.adres:sub(1, 1) == "Q" then
          uitgangen[cel.adres] = staat.q[cel.adres] == true
        end
      end
    end
  end
  return uitgangen, status
end

return plc
