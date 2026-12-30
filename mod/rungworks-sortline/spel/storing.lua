-- Lijst met storingen. Dezelfde storing op dezelfde plek staat er maar een keer in.
local M = {}
local MAX = 100

function M.init() storage.storingen = storage.storingen or {} end

function M.meld(code, entity, gegevens)
  local plek = entity and entity.valid and { x = entity.position.x, y = entity.position.y, vlak = entity.surface.index }
  local sleutel = code .. (plek and (plek.x .. "," .. plek.y) or "")
  for _, s in ipairs(storage.storingen) do
    if s.sleutel == sleutel then s.tick = game.tick; return end
  end
  table.insert(storage.storingen, { sleutel = sleutel, code = code, plek = plek, gegevens = gegevens, tick = game.tick })
  if #storage.storingen > MAX then table.remove(storage.storingen, 1) end
  script.raise_event("rungworks-sortline-storing", { code = code, entity = entity and entity.valid and entity or nil, gegevens = gegevens })
end

function M.weg(code)
  for i = #storage.storingen, 1, -1 do
    if storage.storingen[i].code == code then table.remove(storage.storingen, i) end
  end
end

function M.wis_alles() storage.storingen = {} end

-- Meldingen die vanzelf kunnen overgaan verdwijnen na tien seconden zonder herhaling.
local TIJDELIJK = { geen_aanbod = true, uitgang_vol = true, reject_vol = true }
function M.lijst()
  for i = #storage.storingen, 1, -1 do
    local s = storage.storingen[i]
    if TIJDELIJK[s.code] and game.tick - s.tick > 600 then table.remove(storage.storingen, i) end
  end
  return storage.storingen
end

return M
