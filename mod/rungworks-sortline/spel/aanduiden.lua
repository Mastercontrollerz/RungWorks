-- Wat de speler aanduidt: een selectie van toestellen krijgt een rol.
local ring = require("spel.ring")
local werk = require("spel.werk")

local M = {}
local BAND = { ["transport-belt"] = true, ["underground-belt"] = true, ["splitter"] = true,
  ["lane-splitter"] = true, ["linked-belt"] = true }

local function opvolgers(e)
  if e.type == "underground-belt" and e.belt_to_ground_type == "input" then
    return { e.underground_belt_neighbour }
  end
  return e.belt_neighbours.outputs
end

-- De kortste kring door `start`, of nil. Aftakkingen die niet terugkomen vallen vanzelf af.
local function kring(start)
  local van, rij, i = {}, { start }, 1
  while rij[i] and i <= 5000 do
    local e = rij[i]; i = i + 1
    for _, volgend in ipairs(opvolgers(e)) do
      if volgend == start then
        local pad = { e }
        while e ~= start do e = van[e.unit_number]; pad[#pad + 1] = e end
        return pad
      end
      if not van[volgend.unit_number] then
        van[volgend.unit_number] = e
        rij[#rij + 1] = volgend
      end
    end
  end
end

-- Duid de hele ring aan vanaf een band ervan. Geeft het aantal toestellen.
function M.duid_ring(start)
  local pad = BAND[start.type] and kring(start)
  if not pad then return 0 end
  for n, rol in pairs(storage.ring.rol) do
    if rol == "ring" then storage.ring.rol[n], storage.ring.banden[n] = nil, nil end
  end
  storage.ring.meet = nil
  for _, e in ipairs(pad) do ring.duid_aan(e, "ring") end
  return #pad
end

local function eerste(entities, past)
  for _, e in ipairs(entities) do
    if e.valid and past(e) then return e end
  end
end

-- modus: "ring", "invoer", "klant", "retour", "reject", "stock", "reject_bron", "wis".
-- Geeft true, of false met een reden die ook een locale-sleutel is.
function M.wijs_toe(modus, entities)
  local band = eerste(entities, function(e) return BAND[e.type] end)
  if modus == "ring" then
    for _, e in ipairs(entities) do
      if e.valid and BAND[e.type] and M.duid_ring(e) > 0 then return true end
    end
    return false, "geen_kring"
  elseif modus == "invoer" then
    if not band then return false, "band" end
    for _, e in ipairs(entities) do
      if e.valid and e.type == "transport-belt" and ring.rol(e) ~= "ring" then ring.duid_aan(e, "invoer") end
    end
    return true
  elseif modus == "wis" then
    for _, e in ipairs(entities) do
      if e.valid and e.unit_number then werk.wis(e) end
    end
    return true
  end

  local kist = eerste(entities, function(e) return e.type == "container" or e.type == "logistic-container" end)
  if not kist then return false, "kist" end
  if modus == "stock" or modus == "reject_bron" then
    local arm = eerste(entities, function(e) return e.type == "inserter" end)
    if not arm then return false, "arm" end
    werk.bron(kist, arm, modus == "stock" and "stock" or "reject")
    return true
  end
  local splitter = eerste(entities, function(e) return e.type == "splitter" and ring.rol(e) == "ring" end)
  if not splitter then return false, "splitter" end
  if not werk.koppel_uitgang(splitter, kist, modus) then return false, "geen_kring" end
  return true
end

return M
