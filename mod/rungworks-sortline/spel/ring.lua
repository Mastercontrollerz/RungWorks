-- De ring en de banden die bij het systeem horen. Alleen aangeduide banden worden gelezen.
local M = {}

local function r() return storage.ring end

function M.init()
  storage.ring = storage.ring or { banden = {}, rol = {}, meet = nil, op_meet = {} }
end

function M.duid_aan(e, rol)
  local n = e.unit_number
  if rol then
    r().banden[n], r().rol[n] = e, rol
    if rol == "ring" and not (r().meet and r().meet.valid) then r().meet = e end
  else
    r().banden[n], r().rol[n] = nil, nil
  end
end

function M.rol(e) return e and e.valid and r().rol[e.unit_number] or nil end

function M.ondergronds_paar(e)
  if e.type == "underground-belt" then return e.underground_belt_neighbour end
end

-- Het volgende ringtoestel in de rijrichting.
function M.volgende(e)
  if e.type == "underground-belt" and e.belt_to_ground_type == "input" then
    local ander = e.underground_belt_neighbour
    if ander and M.rol(ander) == "ring" then return ander end
    return nil
  end
  for _, uit in ipairs(e.belt_neighbours.outputs) do
    if M.rol(uit) == "ring" then return uit end
  end
end

-- Het ringtoestel dat vlak voor `e` ligt.
function M.vorige(e)
  for _, in_ in ipairs(e.belt_neighbours.inputs) do
    if M.rol(in_) == "ring" then return in_ end
  end
end

local function ringtoestellen()
  local lijst = {}
  for n, e in pairs(r().banden) do
    if not e.valid then r().banden[n], r().rol[n] = nil, nil
    elseif r().rol[n] == "ring" then lijst[#lijst + 1] = e end
  end
  return lijst
end

function M.gesloten()
  local lijst = ringtoestellen()
  local start = lijst[1]
  if not start then return false end
  local e = start
  for _ = 1, #lijst do
    e = M.volgende(e)
    if not e then return false end
    if e == start then return true end
  end
  return false
end

-- Aantal plaatsen op de ring (8 per tegel, ondergrondse stukken inbegrepen).
function M.capaciteit()
  local n = 0
  for _, e in ipairs(ringtoestellen()) do
    n = n + (e.type == "splitter" and 16 or 8)
    if e.type == "underground-belt" and e.belt_to_ground_type == "input" then
      local a = e.underground_belt_neighbour
      if a then
        n = n + 8 * math.max(0, math.abs(a.position.x - e.position.x) + math.abs(a.position.y - e.position.y) - 1)
      end
    end
  end
  return n
end

function M.stapels(e, uit, gezien)
  uit, gezien = uit or {}, gezien or {}
  for i = 1, e.get_max_transport_line_index() do
    for _, d in ipairs(e.get_transport_line(i).get_detailed_contents()) do
      if not gezien[d.unique_id] then
        gezien[d.unique_id] = true
        uit[#uit + 1] = {
          id = d.unique_id, item = d.stack.name, kwaliteit = d.stack.quality.name,
          aantal = d.stack.count, toestel = e,
        }
      end
    end
  end
  return uit
end

function M.scan()
  local uit, gezien = {}, {}
  for _, e in ipairs(ringtoestellen()) do M.stapels(e, uit, gezien) end
  return uit
end

-- De stapels die sinds de vorige keer op het meetpunt zijn aangekomen.
function M.voorbij_meetpunt()
  local e = r().meet
  if not (e and e.valid) then
    r().meet = ringtoestellen()[1]
    return {}
  end
  local nu, nieuw = {}, {}
  for _, st in ipairs(M.stapels(e)) do
    nu[st.id] = true
    if not r().op_meet[st.id] then nieuw[#nieuw + 1] = st.id end
  end
  r().op_meet = nu
  return nieuw
end

return M
