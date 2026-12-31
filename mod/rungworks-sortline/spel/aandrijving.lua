-- Stroom: de aandrijfkast verbruikt per tegel ring. Zonder werk zakt ze in ecostand naar een tiende.
-- De banden zelf kan het spel niet stilzetten: zonder stroom staan de inducties stil.
local ring = require("spel.ring")
local storing = require("spel.storing")

local M = {}
M.NAAM = "rungworks-sortline-aandrijving"
local PER_TEGEL = 5000 / 60 -- joule per tick: 5 kW
local ECO = 0.1

function M.init()
  storage.kasten = storage.kasten or {}
  storage.stroom = storage.stroom or false
  if storage.eco == nil then storage.eco = true end
end

function M.bouw(e)
  if e.name == M.NAAM then storage.kasten[e.unit_number] = e end
end

local function werk_te_doen()
  local s = storage.s
  return s.opRing > 0 or #s.orders > 0 or next(s.reject) ~= nil
end

-- Geeft of de inducties mogen draaien.
function M.tik()
  local kasten = {}
  for n, e in pairs(storage.kasten) do
    if e.valid then kasten[#kasten + 1] = e else storage.kasten[n] = nil end
  end
  if not storage.stroom then
    for _, e in ipairs(kasten) do e.power_usage = 0 end
    storing.weg("geen_stroom")
    return true
  end
  local verbruik = ring.capaciteit() / 8 * PER_TEGEL
  if storage.eco and not werk_te_doen() then verbruik = verbruik * ECO end
  local aan = false
  for _, e in ipairs(kasten) do
    if e.power_usage ~= verbruik / #kasten then
      e.power_usage = verbruik / #kasten
      e.electric_buffer_size = math.max(verbruik * 2, 1000)
    end
    if e.is_connected_to_electric_network() and e.energy > 0 then aan = true end
  end
  if aan then storing.weg("geen_stroom") else storing.meld("geen_stroom", kasten[1]) end
  return aan
end

return M
