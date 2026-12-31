-- Administratie van een magazijn: aansluitingen, grenzen en bestellingen. Pure Lua, past in `storage`.
local M = {}
M.PER_ZIJDE = 24
M.MODI = { "in", "in_product", "uit_product", "bestelling" }

local RICHTING = { ["in"] = "in", in_product = "in", uit_product = "uit", bestelling = "uit" }
local MET_PRODUCT = { in_product = true, uit_product = true }

function M.sleutel(item, kwaliteit)
  if kwaliteit and kwaliteit ~= "normal" then return item .. "/" .. kwaliteit end
  return item
end

function M.nieuw() return { poorten = {}, grenzen = {}, orders = {}, volgnr = 0 } end

local function geldige_poort(p)
  local zijde, nr = tostring(p):match("^([ab])(%d+)$")
  nr = tonumber(nr)
  return zijde ~= nil and nr >= 1 and nr <= M.PER_ZIJDE
end

-- `modus` nil zet de aansluiting uit.
function M.stel(d, poort, modus, item, kwaliteit)
  if not geldige_poort(poort) then return false, "aansluiting" end
  if modus == nil then d.poorten[poort] = nil; return true end
  if not RICHTING[modus] then return false, "modus" end
  if MET_PRODUCT[modus] and not item then return false, "product" end
  d.poorten[poort] = { modus = modus }
  if MET_PRODUCT[modus] then d.poorten[poort].item, d.poorten[poort].kwaliteit = item, kwaliteit end
  return true
end

-- Richting ("in"/"uit") en filter: nil = alles, "niets", of { item, kwaliteit }. Uit: nil.
function M.filter(d, poort, voorraad)
  local p = d.poorten[poort]
  if not p then return nil end
  if p.modus == "bestelling" then return "uit", "niets" end
  if p.modus == "in" then return "in", nil end
  local k = M.sleutel(p.item, p.kwaliteit)
  local g = d.grenzen[k]
  if p.modus == "in_product" and g and (voorraad[k] or 0) >= g.max then return "in", "niets" end
  return RICHTING[p.modus], { item = p.item, kwaliteit = p.kwaliteit }
end

function M.grens(d, item, kwaliteit, min, max)
  if not (min and max and min >= 0 and max >= 1 and min <= max) then return false, "minimum-maximum" end
  d.grenzen[M.sleutel(item, kwaliteit)] = { item = item, kwaliteit = kwaliteit, min = min, max = max }
  return true
end

function M.wis_grens(d, item, kwaliteit) d.grenzen[M.sleutel(item, kwaliteit)] = nil end

-- Alles wat er ligt of een grens heeft, op naam gesorteerd.
function M.overzicht(d, voorraad)
  local sleutels, lijst = {}, {}
  for k, n in pairs(voorraad) do if n > 0 then sleutels[k] = true end end
  for k in pairs(d.grenzen) do sleutels[k] = true end
  local namen = {}
  for k in pairs(sleutels) do namen[#namen + 1] = k end
  table.sort(namen)
  for _, k in ipairs(namen) do
    local g = d.grenzen[k]
    local item, kwaliteit = k:match("^(.-)/(.+)$")
    local r = { item = item or k, kwaliteit = kwaliteit, aantal = voorraad[k] or 0, status = "ok" }
    if g then
      r.min, r.max = g.min, g.max
      if r.aantal < g.min then r.status, r.tekort = "tekort", g.max - r.aantal
      elseif r.aantal > g.max then r.status, r.over = "boven", r.aantal - g.max end
    end
    lijst[#lijst + 1] = r
  end
  return lijst
end

function M.bestel(d, item, kwaliteit, aantal, banden)
  if not (item and aantal and aantal >= 1 and banden and banden >= 1) then return nil end
  d.volgnr = d.volgnr + 1
  d.orders[#d.orders + 1] = {
    id = d.volgnr, item = item, kwaliteit = kwaliteit, aantal = math.floor(aantal),
    rest = math.floor(aantal), banden = math.floor(banden),
  }
  return d.volgnr
end

local function order(d, id)
  for i, o in ipairs(d.orders) do
    if o.id == id then return o, i end
  end
end

local function laat_los(d, id)
  for _, p in pairs(d.poorten) do
    if p.order == id then p.order = nil end
  end
end

function M.annuleer(d, id)
  local _, i = order(d, id)
  if i then table.remove(d.orders, i); laat_los(d, id) end
end

-- Geef vrije bestel-aansluitingen aan open bestellingen, oudste eerst.
function M.verdeel(d)
  local bezet = {}
  for _, p in pairs(d.poorten) do
    if p.order then bezet[p.order] = (bezet[p.order] or 0) + 1 end
  end
  for _, o in ipairs(d.orders) do
    for _, zijde in ipairs({ "a", "b" }) do
      for nr = 1, M.PER_ZIJDE do
        local p = d.poorten[zijde .. nr]
        if p and p.modus == "bestelling" and not p.order and (bezet[o.id] or 0) < o.banden then
          p.order, bezet[o.id] = o.id, (bezet[o.id] or 0) + 1
        end
      end
    end
  end
end

function M.te_leggen(d, poort)
  local p = d.poorten[poort]
  local o = p and p.order and order(d, p.order)
  if o then return o.item, o.kwaliteit, o.id end
end

function M.gelegd(d, id)
  local o, i = order(d, id)
  if not o then return end
  o.rest = o.rest - 1
  if o.rest <= 0 then table.remove(d.orders, i); laat_los(d, id) end
end

-- Wat bij blauwdrukken en kopiëren meegaat: aansluitingen en grenzen, geen bestellingen. Nil = niets ingesteld.
function M.instellingen(d)
  local t = { poorten = {}, grenzen = {} }
  for k, p in pairs(d.poorten) do t.poorten[k] = { modus = p.modus, item = p.item, kwaliteit = p.kwaliteit } end
  for k, g in pairs(d.grenzen) do
    t.grenzen[k] = { item = g.item, kwaliteit = g.kwaliteit, min = g.min, max = g.max }
  end
  if next(t.poorten) or next(t.grenzen) then return t end
end

function M.neem_over(d, t)
  d.poorten, d.grenzen = {}, {}
  if not t then return end
  for k, p in pairs(t.poorten or {}) do M.stel(d, k, p.modus, p.item, p.kwaliteit) end
  for _, g in pairs(t.grenzen or {}) do M.grens(d, g.item, g.kwaliteit, g.min, g.max) end
end

function M.schoon(d, bestaat)
  for k, p in pairs(d.poorten) do
    if p.item and not bestaat(p.item, p.kwaliteit) then d.poorten[k] = nil end
  end
  for k, g in pairs(d.grenzen) do
    if not bestaat(g.item, g.kwaliteit) then d.grenzen[k] = nil end
  end
  for i = #d.orders, 1, -1 do
    local o = d.orders[i]
    if not bestaat(o.item, o.kwaliteit) then table.remove(d.orders, i); laat_los(d, o.id) end
  end
end

return M
