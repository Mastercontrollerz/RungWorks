-- Verdeling over meerdere afnemers: bijbestellen onder een ondergrens, leveren in blokken
-- om de beurt, en een arm staat alleen aan als zijn eigen blok voorbijkomt.
-- Pure Lua zonder spel-API. De toestand bevat alleen gewone tabellen, zodat ze in `storage` past.
local M = {}

function M.nieuw(opties)
  opties = opties or {}
  return {
    blok = opties.blok or 20, -- items per blok
    modules = {}, volgorde = {}, blokken = {}, stapels = {},
    beurt = 1, gegeven = 0, volgnr = 0,
  }
end

function M.module(s, naam, o)
  if not s.modules[naam] then s.volgorde[#s.volgorde + 1] = naam end
  s.modules[naam] = {
    doel = o.doel, min = o.min, gewicht = o.gewicht or 1,
    open = 0, onderweg = 0,
  }
end

function M.open(s, naam) return s.modules[naam].open end

-- Meld de huidige voorraad. Onder de ondergrens wordt aangevuld tot het doel.
function M.voorraad(s, naam, n)
  local m = s.modules[naam]
  if n + m.open + m.onderweg < m.min then m.open = m.doel - n - m.onderweg end
end

local function volgende_beurt(s)
  s.beurt = s.beurt % #s.volgorde + 1
  s.gegeven = 0
end

-- Welk blok gaat er nu op de band? Elke module krijgt om de beurt `gewicht` blokken.
function M.volgend_blok(s, beschikbaar)
  if beschikbaar <= 0 then return nil end
  for _ = 1, #s.volgorde + 1 do
    local naam = s.volgorde[s.beurt]
    local m = naam and s.modules[naam]
    if m and m.open > 0 and s.gegeven < m.gewicht then
      local n = math.min(s.blok, m.open, beschikbaar)
      m.open, m.onderweg = m.open - n, m.onderweg + n
      s.gegeven = s.gegeven + 1
      s.volgnr = s.volgnr + 1
      local b = { id = s.volgnr, doel = naam, aantal = n }
      s.blokken[b.id] = { doel = naam, rest = n }
      if s.gegeven >= m.gewicht then volgende_beurt(s) end
      return b
    end
    if #s.volgorde > 0 then volgende_beurt(s) end
  end
  return nil
end

-- Stapel `id` op de band hoort bij dit blok.
function M.stapel(s, id, blok) s.stapels[id] = blok end

-- `ids` zijn de stapels die de arm nu kan pakken. Aan als die allemaal van deze module zijn.
function M.arm_mag(s, naam, ids)
  if #ids == 0 then return false end
  for _, id in ipairs(ids) do
    local b = s.blokken[s.stapels[id]]
    if not b or b.doel ~= naam then return false end
  end
  return true
end

function M.ontvangen(s, blok, n)
  local b = assert(s.blokken[blok], "onbekend blok")
  local m = s.modules[b.doel]
  b.rest, m.onderweg = b.rest - n, m.onderweg - n
  if b.rest > 0 then return end
  s.blokken[blok] = nil
  for id, van in pairs(s.stapels) do
    if van == blok then s.stapels[id] = nil end
  end
end

return M
