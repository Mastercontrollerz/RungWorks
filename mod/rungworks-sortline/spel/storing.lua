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
end

function M.weg(code)
  for i = #storage.storingen, 1, -1 do
    if storage.storingen[i].code == code then table.remove(storage.storingen, i) end
  end
end

function M.lijst() return storage.storingen end

return M
