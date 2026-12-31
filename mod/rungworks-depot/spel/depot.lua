-- Koppelt de magazijnadministratie aan het spel.
local V = require("core.voorraad")

local M = {}
local NIETS = "rungworks-depot-niets"
local NORMAAL = "normal"
M.NAMEN = { ["rungworks-depot-magazijn"] = false, ["rungworks-depot-magazijn-staand"] = true }

local N, O, Z, W = defines.direction.north, defines.direction.east, defines.direction.south, defines.direction.west
local TERUG = { [N] = Z, [Z] = N, [O] = W, [W] = O }

function M.init() storage.depots = storage.depots or {} end

function M.van(entity) return entity and entity.valid and storage.depots[entity.unit_number] or nil end

local function inhoud(dep) return dep.entity.get_inventory(defines.inventory.chest) end

-- Onder deze sleutel reizen de instellingen mee in blauwdrukken en geesten.
local MERK = "rungworks-depot"

function M.bouw(entity, tags)
  if M.NAMEN[entity.name] == nil then return end
  storage.depots[entity.unit_number] = { entity = entity, staand = M.NAMEN[entity.name], d = V.nieuw(), poorten = {}, gemeld = {}, voorraad = {} }
  script.register_on_object_destroyed(entity)
  if tags and tags[MERK] then M.neem_over(entity, tags[MERK]) end
end

function M.instellingen(entity)
  local dep = M.van(entity)
  return dep and V.instellingen(dep.d)
end

-- Plaats en buitenwaartse richting van aansluiting "a7", "b12", ...
local function plaats(dep, poort)
  local zijde, nr = poort:match("^([ab])(%d+)$")
  local lang = -12.5 + tonumber(nr)
  local dwars = zijde == "a" and -3.5 or 3.5
  local p = dep.entity.position
  if dep.staand then return { p.x + dwars, p.y + lang }, zijde == "a" and W or O end
  return { p.x + lang, p.y + dwars }, zijde == "a" and N or Z
end

local function bestaat(item, kwaliteit)
  return prototypes.item[item] ~= nil and (kwaliteit == nil or prototypes.quality[kwaliteit] ~= nil)
end
function M.schoon_een(dep) V.schoon(dep.d, bestaat) end

-- Wat nog op de loader ligt gaat terug naar `naar` (inventaris), anders verdwijnt het.
local function haal_weg(loader, naar)
  if not (loader and loader.valid) then return end
  for i = 1, loader.get_max_transport_line_index() do
    local lijn = loader.get_transport_line(i)
    if naar then
      for j = #lijn, 1, -1 do
        local st = lijn[j]
        if st.valid_for_read then naar.insert(st) end
      end
    end
    lijn.clear()
  end
  loader.destroy()
end

-- Zet de loader van een aansluiting gelijk aan de instelling.
local function pas_toe(dep, poort, voorraad)
  local richting, filter = V.filter(dep.d, poort, voorraad)
  local loader = dep.poorten[poort]
  if loader and not loader.valid then loader = nil end
  if not richting then
    haal_weg(loader, inhoud(dep))
    dep.poorten[poort] = nil
    return
  end
  local soort = richting == "in" and "input" or "output"
  if loader and loader.loader_type ~= soort then haal_weg(loader, inhoud(dep)); loader = nil end
  if not loader then
    local pos, buiten = plaats(dep, poort)
    loader = dep.entity.surface.create_entity({
      name = "rungworks-depot-poort", position = pos, force = dep.entity.force,
      direction = richting == "in" and TERUG[buiten] or buiten, type = soort,
    })
    if not loader then return end
    loader.destructible = false
    dep.poorten[poort] = loader
  end
  local wil
  if filter == "niets" then wil = { name = NIETS, quality = NORMAAL }
  elseif filter then wil = { name = filter.item, quality = filter.kwaliteit or NORMAAL } end
  if wil then
    loader.loader_filter_mode = "whitelist"
    loader.set_filter(1, { name = wil.name, quality = wil.quality, comparator = "=" })
  else
    loader.set_filter(1, nil)
    loader.loader_filter_mode = "none"
  end
end

function M.tel(dep)
  local n = {}
  for _, s in ipairs(inhoud(dep).get_contents()) do
    local k = V.sleutel(s.name, s.quality)
    n[k] = (n[k] or 0) + s.count
  end
  return n
end

function M.stel_poort(entity, poort, modus, item, kwaliteit)
  local dep = M.van(entity)
  if not dep then return false, "magazijn" end
  local ok, reden = V.stel(dep.d, poort, modus, item, kwaliteit)
  if ok then
    local oud = dep.poorten[poort]
    -- Een nieuwe instelling begint met een lege loader.
    if oud then haal_weg(oud, inhoud(dep)); dep.poorten[poort] = nil end
    pas_toe(dep, poort, M.tel(dep))
  end
  return ok, reden
end

local function ververs(dep)
  local voorraad = M.tel(dep)
  dep.voorraad = voorraad
  V.verdeel(dep.d)
  for poort in pairs(dep.d.poorten) do pas_toe(dep, poort, voorraad) end
  local tekort = {}
  for _, r in ipairs(V.overzicht(dep.d, voorraad)) do
    if r.status == "tekort" then
      local k = V.sleutel(r.item, r.kwaliteit)
      tekort[k] = true
      if not dep.gemeld[k] then
        script.raise_event("rungworks-depot-tekort", {
          magazijn = dep.entity, item = r.item, kwaliteit = r.kwaliteit or NORMAAL, tekort = r.tekort,
        })
      end
    end
  end
  dep.gemeld = tekort
end

-- Bestel-aansluitingen: het script legt de stuks er zelf op, zodat het aantal precies klopt.
local function leg(dep, poort, loader)
  local item, kwaliteit, id = V.te_leggen(dep.d, poort)
  if not item then return end
  -- Is het er niet, zoek dan niet elke tick alle vakken af.
  if (dep.voorraad[V.sleutel(item, kwaliteit)] or 0) == 0 then return end
  local wat = { name = item, quality = kwaliteit or NORMAAL }
  local inv = inhoud(dep)
  for i = 1, 2 do
    local lijn = loader.get_transport_line(i)
    if lijn.can_insert_at_back() then
      local stapel = inv.find_item_stack(wat)
      if not stapel then return end
      if lijn.insert_at_back(stapel, 1) then
        stapel.count = stapel.count - 1
        V.gelegd(dep.d, id)
        item, kwaliteit, id = V.te_leggen(dep.d, poort)
        if not item then return end
        wat = { name = item, quality = kwaliteit or NORMAAL }
      end
    end
  end
end

function M.tik(tick)
  for n, dep in pairs(storage.depots) do
    if not dep.entity.valid then
      M.ruim_op(n)
    else
      if (tick + n) % 10 == 0 then ververs(dep) end
      if dep.d.orders[1] then
        for poort, loader in pairs(dep.poorten) do
          if loader.valid then leg(dep, poort, loader) end
        end
      end
    end
  end
end

function M.ruim_op(n, naar)
  local dep = storage.depots[n]
  if not dep then return end
  for _, loader in pairs(dep.poorten) do haal_weg(loader, naar) end
  storage.depots[n] = nil
end

function M.bestel(entity, item, aantal, banden, kwaliteit)
  local dep = M.van(entity)
  if not dep then return nil end
  local id = V.bestel(dep.d, item, kwaliteit or NORMAAL, aantal, banden)
  if id then ververs(dep) end
  return id
end

function M.neem_over(entity, t)
  local dep = M.van(entity)
  if not dep then return end
  for poort, loader in pairs(dep.poorten) do haal_weg(loader, inhoud(dep)); dep.poorten[poort] = nil end
  V.neem_over(dep.d, t)
  M.schoon_een(dep)
  ververs(dep)
end

function M.kopieer(van, naar)
  if M.van(van) and M.van(naar) then M.neem_over(naar, M.instellingen(van)) end
end

-- Zet de instellingen bij de magazijnen in een blauwdruk; `mapping` is index -> entiteit.
function M.blauwdruk(doel, mapping)
  for index, entity in pairs(mapping) do
    local t = entity.valid and M.instellingen(entity)
    if t then doel.set_blueprint_entity_tag(index, MERK, t) end
  end
end

-- Vernield: onthoud de instellingen tot de geest er is.
function M.onthoud(entity)
  storage.vernield = storage.vernield or {}
  storage.vernield[entity.unit_number] = M.instellingen(entity)
end

function M.geest(nummer, geest)
  local t = storage.vernield and storage.vernield[nummer]
  if not t then return end
  storage.vernield[nummer] = nil
  if geest and geest.valid then
    local tags = geest.tags or {}
    tags[MERK] = t
    geest.tags = tags
  end
end

function M.schoon()
  for _, dep in pairs(storage.depots) do M.schoon_een(dep) end
end

return M
