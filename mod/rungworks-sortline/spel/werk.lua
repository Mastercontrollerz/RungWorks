-- Koppelt de administratie aan het spel: inductie, uitgangen, rondes en voorraad.
local sorter = require("core.sorter")
local ring = require("spel.ring")
local uitgang = require("spel.uitgang")
local storing = require("spel.storing")
local aandrijving = require("spel.aandrijving")

local M = {}
local NORMAAL = "normal"

function M.init()
  ring.init(); storing.init(); aandrijving.init()
  storage.s = storage.s or sorter.nieuw()
  storage.vulgrens = storage.vulgrens or 0.7
  storage.uitgangen = storage.uitgangen or {}
  storage.bronnen = storage.bronnen or {}
  storage.weg = storage.weg or {}       -- stapel -> "stock" of "reject"
  storage.kwijt = storage.kwijt or {}   -- stapel -> keren niet gezien
  storage.poorten = storage.poorten or {}
  storage.gestart = storage.gestart or {} -- stapels die het meetpunt al eens zagen
end

local function bestaat(item, kwaliteit)
  return prototypes.item[item] ~= nil and (kwaliteit == nil or prototypes.quality[kwaliteit] ~= nil)
end

-- Na het toevoegen of verwijderen van mods.
function M.schoon()
  sorter.schoon(storage.s, bestaat)
  for n, b in pairs(storage.bronnen) do
    if b.wacht and not bestaat(b.wacht.item, b.wacht.kwaliteit) then
      sorter.weg(storage.s, "p" .. n)
      b.wacht = nil
    end
  end
end

-- Is er geen klantuitgang meer voor deze kist, dan vervallen haar regels en bestellingen.
local function vergeet(naam)
  for _, u in pairs(storage.uitgangen) do
    if u.rol == "klant" and u.naam == naam then return end
  end
  sorter.wis_doel(storage.s, naam)
end

local function naam_van(kist) return tostring(kist.unit_number) end
local function inhoud(kist) return kist.get_inventory(defines.inventory.chest) end

---------------------------------------------------------------- koppelen

-- De afvoerkant is de kant tegenover de kant waar de ring verdergaat.
local function afvoerkant(splitter)
  local f = ({ [defines.direction.east] = { 1, 0 }, [defines.direction.west] = { -1, 0 },
    [defines.direction.south] = { 0, 1 }, [defines.direction.north] = { 0, -1 } })[splitter.direction]
  local links = { f[2], -f[1] }
  local door = ring.volgende(splitter)
  if not door then return nil end
  local dot = (door.position.x - splitter.position.x) * links[1] + (door.position.y - splitter.position.y) * links[2]
  return dot > 0 and "right" or "left"
end

function M.koppel_uitgang(splitter, kist, rol)
  local kant = afvoerkant(splitter)
  if not kant then return false, "ring" end
  local vorig = storage.uitgangen[splitter.unit_number]
  storage.uitgangen[splitter.unit_number] = { splitter = splitter, kist = kist, kant = kant, rol = rol or "klant", gezien = {}, naam = naam_van(kist) }
  uitgang.dicht(splitter, kant)
  if vorig then vergeet(vorig.naam) end
  return true
end

function M.bron(kist, arm, rol)
  arm.use_filters = true
  arm.inserter_stack_size_override = 1
  arm.disabled_by_script = true
  storage.bronnen[arm.unit_number] = { arm = arm, kist = kist, rol = rol or "stock" }
end

function M.regel(kist, item, min, max, kwaliteit)
  return sorter.regel(storage.s, naam_van(kist), item, kwaliteit or NORMAAL, min, max)
end

function M.bestel(kist, item, aantal, kwaliteit)
  return sorter.bestel(storage.s, { doel = naam_van(kist), item = item, kwaliteit = kwaliteit or NORMAAL, aantal = aantal })
end

function M.instelling(naam, waarde)
  if naam == "vulgrens" and waarde >= 0.1 and waarde <= 0.95 then storage.vulgrens = waarde
  elseif naam == "rondes" and waarde >= 1 and waarde <= 20 then storage.s.maxRondes = math.floor(waarde)
  elseif naam == "stroom" or naam == "eco" then storage[naam] = waarde == 1
  else return false end
  return true
end

-- Haal een toestel uit het systeem.
function M.wis(e)
  local n = e.unit_number
  local u = storage.uitgangen[n]
  if u then
    u.splitter.splitter_filter = nil
    u.splitter.splitter_output_priority = "none"
    storage.uitgangen[n] = nil
    vergeet(u.naam)
  end
  for k, v in pairs(storage.uitgangen) do
    if v.kist == e then storage.uitgangen[k] = nil; uitgang.dicht(v.splitter, v.kant); vergeet(v.naam) end
  end
  for k, b in pairs(storage.bronnen) do
    if b.arm == e or b.kist == e then
      if b.wacht then sorter.weg(storage.s, "p" .. k) end
      b.arm.disabled_by_script = false
      storage.bronnen[k] = nil
    end
  end
  if storage.ring.rol[n] == "invoer" and storage.poorten[n] ~= nil then
    e.get_or_create_control_behavior().circuit_enable_disable = false
    local anker = e.surface.find_entity("rungworks-sortline-poort", e.position)
    if anker then anker.destroy() end
    storage.poorten[n] = nil
  end
  ring.duid_aan(e, nil)
end

---------------------------------------------------------------- uitgangen

-- De banden van de afvoer: vanaf de splitter tot waar de band stopt.
local function afvoerbanden(u)
  local lijst = {}
  local e
  for _, b in ipairs(u.splitter.belt_neighbours.outputs) do
    if ring.rol(b) ~= "ring" then e = b end
  end
  while e and #lijst < 20 do
    lijst[#lijst + 1] = e
    e = e.belt_neighbours.outputs[1]
  end
  return lijst
end

local function onderweg_naar_kist(u, banden, item)
  local n = 0
  for _, b in ipairs(banden) do
    for _, st in ipairs(ring.stapels(b)) do
      if st.item == item then n = n + st.aantal end
    end
  end
  for _, arm in ipairs(u.kist.surface.find_entities_filtered({ position = u.kist.position, radius = 3, type = "inserter" })) do
    if arm.drop_target == u.kist and arm.held_stack.valid_for_read and arm.held_stack.name == item then
      n = n + arm.held_stack.count
    end
  end
  return n
end

local function plaats_in_kist(u, banden, item)
  return inhoud(u.kist).get_insertable_count(item) > onderweg_naar_kist(u, banden, item)
end

local function wil_hebben(u, banden, st)
  if u.rol ~= "klant" then
    if storage.weg[st.id] ~= (u.rol == "retour" and "stock" or "reject") then return false end
  elseif not sorter.wil(storage.s, st.id, naam_van(u.kist)) then
    return false
  end
  -- Een volle kist krijgt niets: de stapel blijft rondrijden, anders loopt de ring vast.
  if not plaats_in_kist(u, banden, st.item) then
    storing.meld(u.rol == "reject" and "reject_vol" or "uitgang_vol", u.kist, { item = st.item })
    return false
  end
  return true
end

local function doe_uitgang(u)
  local banden = afvoerbanden(u)
  -- Wat op de afvoer verschijnt is geleverd.
  local nu = {}
  for i = 1, math.min(2, #banden) do
    for _, st in ipairs(ring.stapels(banden[i])) do
      nu[st.id] = true
      if not u.gezien[st.id] and storage.s.stapels[st.id] then
        if u.rol == "klant" and sorter.bij_afslag(storage.s, st.id, naam_van(u.kist)) == "afvoeren" then
          script.raise_event("rungworks-sortline-aankomst", { kist = u.kist, item = st.item, aantal = st.aantal })
        else
          sorter.weg(storage.s, st.id)
        end
      end
      if not u.gezien[st.id] then storage.weg[st.id] = nil end
    end
  end
  u.gezien = nu

  -- Filter openzetten voor de eerste gewenste stapel die eraan komt.
  local aankomend = {}
  local voor = ring.vorige(u.splitter)
  local gezien = {}
  ring.stapels(u.splitter, aankomend, gezien)
  if voor then ring.stapels(voor, aankomend, gezien) end
  local open
  for _, st in ipairs(aankomend) do
    if not nu[st.id] and wil_hebben(u, banden, st) then open = st; break end
  end
  if open then
    uitgang.open_voor(u.splitter, u.kant, open.item, open.kwaliteit)
  else
    uitgang.dicht(u.splitter, u.kant)
  end
end

local function voorraad_bijwerken()
  for _, u in pairs(storage.uitgangen) do
    if u.rol == "klant" then
      local naam, banden = naam_van(u.kist), afvoerbanden(u)
      for _, regel in pairs(storage.s.regels) do
        if regel.naam == naam then
          local n = inhoud(u.kist).get_item_count({ name = regel.item, quality = regel.kwaliteit })
            + onderweg_naar_kist(u, banden, regel.item)
          sorter.voorraad(storage.s, naam, regel.item, regel.kwaliteit, n)
        end
      end
    end
  end
end

---------------------------------------------------------------- inductie

local function reserve(arm) return "p" .. arm.unit_number end

local function reject_bijwerken()
  local reject = {}
  for _, b in pairs(storage.bronnen) do
    if b.rol == "reject" then
      for _, s in ipairs(inhoud(b.kist).get_contents()) do
        local k = sorter.sleutel(s.name, s.quality)
        reject[k] = (reject[k] or 0) + s.count
      end
    end
  end
  storage.s.reject = reject
end

local function doe_bron(n, b, gesloten)
  local arm, s = b.arm, storage.s
  if b.wacht then
    -- Na tien seconden met een lege hand komt die stapel niet meer: geef de reservering vrij.
    if game.tick - b.wacht.sinds <= 600 or arm.held_stack.valid_for_read then return end
    sorter.weg(s, "p" .. n)
    b.wacht = nil
  end
  if not gesloten or s.opRing >= s.maxOpRing then arm.disabled_by_script = true; return end
  local stock = {}
  if b.rol == "stock" then
    for _, st in ipairs(inhoud(b.kist).get_contents()) do
      stock[sorter.sleutel(st.name, st.quality)] = st.count
    end
  end
  local lading = sorter.volgende(s, stock, 1, naam_van(b.kist))
  if not lading or lading.bron ~= b.rol then
    arm.disabled_by_script = true
    return
  end
  -- Ligt het verkeerde item nog in de hand, dan eerst dat kwijt.
  local hand = arm.held_stack
  if not (hand.valid_for_read and hand.name ~= lading.item) then
    sorter.op_ring(s, reserve(arm), lading)
    b.wacht = { item = lading.item, kwaliteit = lading.kwaliteit or NORMAAL, sinds = game.tick }
    arm.set_filter(1, { name = lading.item, quality = b.wacht.kwaliteit, comparator = "=" })
  end
  arm.disabled_by_script = false
end

-- De ringtoestellen waar een arm zijn stapel neerlegt.
local function neergelegd(b, st)
  local d = b.arm.drop_position
  local p = st.toestel.position
  return math.abs(p.x - d.x) <= 1.5 and math.abs(p.y - d.y) <= 1.5
end

local function registreer(stapels)
  local s = storage.s
  for _, st in ipairs(stapels) do
    if not s.stapels[st.id] and not storage.weg[st.id] then
      local van
      for _, b in pairs(storage.bronnen) do
        local w = b.wacht
        if w and w.item == st.item and w.kwaliteit == st.kwaliteit and neergelegd(b, st) then van = b; break end
      end
      if van then
        sorter.hernoem(s, reserve(van.arm), st.id)
        van.wacht = nil
        van.arm.disabled_by_script = true
      else
        sorter.invoer(s, st.id, st.item, st.kwaliteit, st.aantal)
      end
    end
  end
end

-- Poorten op invoerlijnen gaan dicht als de ring vol is.
local function doe_poorten(dicht)
  for n, e in pairs(storage.ring.banden) do
    if e.valid and storage.ring.rol[n] == "invoer" and storage.poorten[n] ~= dicht then
      local anker = e.surface.find_entity("rungworks-sortline-poort", e.position)
      if not anker then
        anker = e.surface.create_entity({ name = "rungworks-sortline-poort", position = e.position, force = e.force })
        anker.destructible = false
      end
      -- Ook bij een hergebruikt anker: na slopen en herbouwen van de band is de draad weg.
      anker.get_wire_connector(defines.wire_connector_id.circuit_red, true).connect_to(
        e.get_wire_connector(defines.wire_connector_id.circuit_red, true), false, defines.wire_origin.script)
      local cb = e.get_or_create_control_behavior()
      cb.circuit_enable_disable = true
      cb.circuit_condition = {
        first_signal = { type = "virtual", name = "signal-A" }, comparator = dicht and ">" or "=", constant = 0,
      }
      storage.poorten[n] = dicht
    end
  end
end

---------------------------------------------------------------- tik

local function heeft_reject()
  for _, u in pairs(storage.uitgangen) do
    if u.rol == "reject" and u.splitter.valid and u.kist.valid then return true end
  end
  return false
end

local function kan_naar(rol, item)
  for _, u in pairs(storage.uitgangen) do
    if u.rol == rol and u.kist.valid and inhoud(u.kist).get_insertable_count(item) > 0 then return true end
  end
  return false
end

-- Een ronde telt pas vanaf de tweede keer langs het meetpunt: de eerste keer
-- is de stapel nog niet de hele ring rond geweest.
local function doe_rondes()
  for _, id in ipairs(ring.voorbij_meetpunt()) do
    local st = storage.s.stapels[id]
    if st and not storage.gestart[id] then
      storage.gestart[id] = true
    elseif st then
      local retour = kan_naar("retour", st.item)
      if retour or kan_naar("reject", st.item) then
        local uit = sorter.einde_ring(storage.s, id, retour)
        if uit ~= "rond" then storage.weg[id] = uit end
      else
        storing.meld("reject_vol", nil, { item = st.item })
      end
    end
  end
end

-- Bestellingen zonder uitgang of zonder plaats in de kist krijgen niets op de ring.
local function blokkeer_bijwerken()
  local s, banden = storage.s, {}
  local onderweg = {}
  for _, o in ipairs(s.orders) do
    local k = o.doel .. "|" .. sorter.sleutel(o.item, o.kwaliteit)
    onderweg[k] = (onderweg[k] or 0) + o.onderweg
  end
  for _, o in ipairs(s.orders) do
    local vrij, vol = false, nil
    for n, u in pairs(storage.uitgangen) do
      if u.rol == "klant" and u.naam == o.doel and u.splitter.valid and u.kist.valid then
        banden[n] = banden[n] or afvoerbanden(u)
        local k = o.doel .. "|" .. sorter.sleutel(o.item, o.kwaliteit)
        if inhoud(u.kist).get_insertable_count(o.item) > onderweg_naar_kist(u, banden[n], o.item) + onderweg[k] then
          vrij = true
        else
          vol = u.kist
        end
      end
    end
    sorter.blokkeer(s, o.id, not vrij)
    if not vrij and vol and o.onderweg == 0 then storing.meld("uitgang_vol", vol, { item = o.item }) end
  end
end

local function opruimen()
  for n, u in pairs(storage.uitgangen) do
    if not (u.splitter.valid and u.kist.valid) then
      storing.meld("toestel_weg", u.splitter.valid and u.splitter or nil)
      if u.splitter.valid then uitgang.dicht(u.splitter, u.kant) end
      storage.uitgangen[n] = nil
      if not u.kist.valid then vergeet(u.naam) end
    end
  end
  for n, b in pairs(storage.bronnen) do
    if not (b.arm.valid and b.kist.valid) then
      storing.meld("toestel_weg", b.arm.valid and b.arm or nil)
      if b.wacht then sorter.weg(storage.s, "p" .. n) end
      storage.bronnen[n] = nil
    end
  end
end

-- Stapels die nergens meer liggen: na een paar keer opnieuw bestellen.
local function zoek_kwijt(gezien)
  for id in pairs(storage.s.stapels) do
    if type(id) == "number" then
      if gezien[id] then
        storage.kwijt[id] = nil
      else
        storage.kwijt[id] = (storage.kwijt[id] or 0) + 1
        if storage.kwijt[id] >= 15 then
          storage.kwijt[id] = nil
          sorter.weg(storage.s, id)
          storing.meld("stapel_weg", nil)
        end
      end
    end
  end
end

function M.tik()
  opruimen()
  local s = storage.s
  local gesloten = ring.gesloten()
  if gesloten then storing.weg("ring_open") elseif next(storage.ring.banden) then storing.meld("ring_open", nil) end
  storage.gesloten = gesloten
  local reject = heeft_reject()
  if reject then storing.weg("geen_reject") elseif next(storage.uitgangen) then storing.meld("geen_reject", nil) end

  local stapels = ring.scan()
  local gezien = {}
  for _, st in ipairs(stapels) do gezien[st.id] = true end

  -- Bedorven stapels tellen niet meer en gaan naar de reject.
  for _, st in ipairs(stapels) do
    local oud = s.stapels[st.id]
    if oud and oud.item ~= st.item then
      sorter.bedorven(s, st.id)
      storage.weg[st.id] = "reject"
    end
  end

  for _, u in pairs(storage.uitgangen) do doe_uitgang(u) end
  registreer(stapels)
  doe_rondes()
  zoek_kwijt(gezien)
  reject_bijwerken()
  -- Stapels die op weg naar buiten zijn tellen niet in de administratie, maar liggen er nog wel.
  local los = 0
  for _, st in ipairs(stapels) do
    if not s.stapels[st.id] then los = los + st.aantal end
  end
  s.maxOpRing = math.floor(ring.capaciteit() * storage.vulgrens) - los
  if game.tick % 60 < 2 then
    voorraad_bijwerken()
    for id in pairs(storage.gestart) do
      if not s.stapels[id] then storage.gestart[id] = nil end
    end
  end
  blokkeer_bijwerken()
  local aan = aandrijving.tik()
  for _, rol in ipairs({ "reject", "stock" }) do
    for n, b in pairs(storage.bronnen) do
      if b.rol == rol then doe_bron(n, b, gesloten and reject and aan) end
    end
  end
  doe_poorten(not reject or s.opRing >= s.maxOpRing)

  for _, o in ipairs(s.orders) do
    if not o.geblokkeerd and o.geleverd + o.onderweg == 0 and next(storage.bronnen) and s.opRing < s.maxOpRing then
      local heeft = false
      for _, b in pairs(storage.bronnen) do
        if inhoud(b.kist).get_item_count(o.item) > 0 then heeft = true end
      end
      if not heeft then storing.meld("geen_aanbod", nil, { item = o.item }) end
    end
  end
end

return M
