-- Sorterlogica: welke stapel gaat op de ring, waar gaat ze eraf, en wat gebeurt er met de rest.
-- Pure Lua zonder spel-API. De toestand bevat alleen gewone tabellen, zodat ze in `storage` past.
local M = {}

local function sleutel(item, kwaliteit)
  if kwaliteit and kwaliteit ~= "normal" then return item .. "/" .. kwaliteit end
  return item
end

M.sleutel = sleutel

function M.nieuw(opties)
  opties = opties or {}
  return {
    maxOpRing = opties.maxOpRing or 100, -- items tegelijk op de ring
    maxRondes = opties.maxRondes or 3,
    modules = {}, orders = {}, stapels = {}, reject = {}, regels = {},
    volgnr = 0, opRing = 0,
  }
end

function M.module(s, naam) s.modules[naam] = s.modules[naam] or { open = true } end
function M.zet_open(s, naam, open) M.module(s, naam); s.modules[naam].open = open and true or false end

local function is_open(s, naam) return s.modules[naam] ~= nil and s.modules[naam].open end

function M.order(s, id)
  for i, o in ipairs(s.orders) do
    if o.id == id then return o, i end
  end
end

function M.bestel(s, vraag)
  M.module(s, vraag.doel)
  s.volgnr = s.volgnr + 1
  s.orders[#s.orders + 1] = {
    id = s.volgnr, doel = vraag.doel, item = vraag.item, kwaliteit = vraag.kwaliteit,
    aantal = vraag.aantal, prioriteit = vraag.prioriteit or 0, geleverd = 0, onderweg = 0,
  }
  return s.volgnr
end

function M.in_reject(s, item, kwaliteit) return s.reject[sleutel(item, kwaliteit)] or 0 end

-- Wat moet er nu op de ring? `stock` is { [item of "item/kwaliteit"] = aantal }, `max` de stapelgrootte.
-- De reject-voorraad gaat altijd voor de stock.
-- `zelf` is de kist waaruit geladen wordt: die mag zichzelf niet bevoorraden.
function M.volgende(s, stock, max, zelf)
  local ruimte = s.maxOpRing - s.opRing
  if ruimte <= 0 then return nil end
  local beste, bron, voorraad
  for _, o in ipairs(s.orders) do -- staat in volgorde van bestellen
    if o.doel ~= zelf and is_open(s, o.doel) and not o.geblokkeerd and o.aantal - o.geleverd - o.onderweg > 0
        and (not beste or o.prioriteit > beste.prioriteit) then
      local k = sleutel(o.item, o.kwaliteit)
      if (s.reject[k] or 0) > 0 then
        beste, bron, voorraad = o, "reject", s.reject[k]
      elseif (stock[k] or 0) > 0 then
        beste, bron, voorraad = o, "stock", stock[k]
      end
    end
  end
  if not beste then return nil end
  return {
    bron = bron, order = beste.id, doel = beste.doel, item = beste.item, kwaliteit = beste.kwaliteit,
    aantal = math.min(max, ruimte, voorraad, beste.aantal - beste.geleverd - beste.onderweg),
  }
end

-- Een geblokkeerde bestelling (geen plaats of geen uitgang) krijgt voorlopig niets op de ring.
function M.blokkeer(s, id, geblokkeerd)
  local o = M.order(s, id)
  if o then o.geblokkeerd = geblokkeerd or nil end
end

-- Meld dat de lading van `volgende` als stapel `id` op de ring ligt.
function M.op_ring(s, id, lading)
  local o = assert(M.order(s, lading.order), "onbekende order")
  o.onderweg = o.onderweg + lading.aantal
  s.opRing = s.opRing + lading.aantal
  if lading.bron == "reject" then
    local k = sleutel(lading.item, lading.kwaliteit)
    s.reject[k] = s.reject[k] - lading.aantal
  end
  s.stapels[id] = {
    order = lading.order, item = lading.item, kwaliteit = lading.kwaliteit,
    aantal = lading.aantal, rondes = 0,
  }
end

-- Haal de stapel uit de administratie en geef haar aantal terug aan de order.
local function neem(s, id)
  local st = s.stapels[id]
  if not st then return nil end
  s.stapels[id] = nil
  s.opRing = s.opRing - st.aantal
  local o = st.order and M.order(s, st.order)
  if o then o.onderweg = o.onderweg - st.aantal end
  return st, o
end

function M.weg(s, id) neem(s, id) end

function M.bedorven(s, id)
  neem(s, id)
  return "reject"
end

-- Een gereserveerde stapel krijgt zijn echte nummer zodra hij op de band ligt.
function M.hernoem(s, oud, nieuw)
  s.stapels[nieuw], s.stapels[oud] = s.stapels[oud], nil
end

-- Een stapel die zonder bestelling op de ring komt (invoerlijn).
function M.invoer(s, id, item, kwaliteit, aantal)
  s.stapels[id] = { item = item, kwaliteit = kwaliteit, aantal = aantal, rondes = 0 }
  s.opRing = s.opRing + aantal
end

-- De bestelling van `naam` waar deze stapel voor telt: zelfde product, hoogste prioriteit, dan oudste.
-- Stapels van hetzelfde product zijn uitwisselbaar.
local function kandidaat(s, st, naam)
  if not st or not is_open(s, naam) then return nil end
  local beste
  for _, o in ipairs(s.orders) do
    if o.doel == naam and sleutel(o.item, o.kwaliteit) == sleutel(st.item, st.kwaliteit)
        and o.aantal > o.geleverd and (not beste or o.prioriteit > beste.prioriteit) then
      beste = o
    end
  end
  return beste
end

function M.wil(s, id, naam) return kandidaat(s, s.stapels[id], naam) ~= nil end

function M.bij_afslag(s, id, naam)
  local o = kandidaat(s, s.stapels[id], naam)
  if not o then return "door" end
  local st = neem(s, id)
  o.geleverd = o.geleverd + st.aantal
  if o.geleverd >= o.aantal then
    local _, i = M.order(s, o.id)
    table.remove(s.orders, i)
  end
  return "afvoeren"
end

-- De stapel is aan het eind van de ring: "rond", "stock" of "reject".
function M.einde_ring(s, id, stockKan)
  local st = s.stapels[id]
  if not st then return "reject" end
  st.rondes = st.rondes + 1
  if st.rondes < s.maxRondes then return "rond" end
  neem(s, id)
  if stockKan then return "stock" end
  local k = sleutel(st.item, st.kwaliteit)
  s.reject[k] = (s.reject[k] or 0) + st.aantal
  return "reject"
end

local function regelsleutel(naam, item, kwaliteit) return naam .. "|" .. sleutel(item, kwaliteit) end

function M.wis_regel(s, naam, item, kwaliteit)
  s.regels[regelsleutel(naam, item, kwaliteit)] = nil
  for i = #s.orders, 1, -1 do
    local o = s.orders[i]
    if o.doel == naam and sleutel(o.item, o.kwaliteit) == sleutel(item, kwaliteit) then
      table.remove(s.orders, i)
    end
  end
end

-- Onder `min` wordt aangevuld tot `max`.
function M.regel(s, naam, item, kwaliteit, min, max)
  if not (min and max and min >= 1 and min <= max) then return false, "minimum-maximum" end
  M.module(s, naam)
  local oud = s.regels[regelsleutel(naam, item, kwaliteit)]
  if oud and (oud.min ~= min or oud.max ~= max) then
    -- De bestelling van de oude regel vervalt; handmatige bestellingen blijven.
    for i = #s.orders, 1, -1 do
      local o = s.orders[i]
      if o.regel and o.doel == naam and sleutel(o.item, o.kwaliteit) == sleutel(item, kwaliteit) then
        table.remove(s.orders, i)
      end
    end
  end
  s.regels[regelsleutel(naam, item, kwaliteit)] = { min = min, max = max, naam = naam, item = item, kwaliteit = kwaliteit }
  return true
end

-- Meld dat er `n` in de ontvangstkist liggen. Geeft het nummer van een nieuwe bestelling, of nil.
function M.voorraad(s, naam, item, kwaliteit, n)
  local r = s.regels[regelsleutel(naam, item, kwaliteit)]
  if not r then return nil end
  for _, o in ipairs(s.orders) do
    if o.doel == naam and sleutel(o.item, o.kwaliteit) == sleutel(item, kwaliteit) then
      n = n + o.aantal - o.geleverd
    end
  end
  if n >= r.min then return nil end
  local id = M.bestel(s, { doel = naam, item = item, kwaliteit = kwaliteit, aantal = r.max - n })
  M.order(s, id).regel = true
  return id
end

-- De bestemming bestaat niet meer: haar regels en bestellingen vervallen.
function M.wis_doel(s, naam)
  for k, r in pairs(s.regels) do
    if r.naam == naam then s.regels[k] = nil end
  end
  for i = #s.orders, 1, -1 do
    if s.orders[i].doel == naam then table.remove(s.orders, i) end
  end
  s.modules[naam] = nil
end

-- Vergeet alles wat over producten gaat die niet meer bestaan (verwijderde mod).
function M.schoon(s, bestaat)
  for k, r in pairs(s.regels) do
    if not bestaat(r.item, r.kwaliteit) then s.regels[k] = nil end
  end
  local weg = {}
  for id, st in pairs(s.stapels) do
    if not bestaat(st.item, st.kwaliteit) then weg[#weg + 1] = id end
  end
  for _, id in ipairs(weg) do neem(s, id) end
  for i = #s.orders, 1, -1 do
    if not bestaat(s.orders[i].item, s.orders[i].kwaliteit) then table.remove(s.orders, i) end
  end
end

return M
