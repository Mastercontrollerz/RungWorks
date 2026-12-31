-- Beslist wat er met elk tekort gebeurt. Pure Lua.
local M = {}

local function sleutel(doel, item, kwaliteit)
  local k = doel .. "|" .. item
  if kwaliteit and kwaliteit ~= "normal" then k = k .. "/" .. kwaliteit end
  return k
end

-- tekorten = { { doel, item, kwaliteit, aantal, route } }, orders = open bestellingen van de sorter,
-- geheugen = tekorten die de vorige ronde al openstonden zonder bestelling.
-- Geeft de regels met hun stand ("wacht", "bestel", "onderweg", "geen_route", "uit") en het nieuwe geheugen.
function M.beslis(tekorten, orders, geheugen, automatisch)
  local open = {}
  for _, o in ipairs(orders) do
    local k = sleutel(o.doel, o.item, o.kwaliteit)
    open[k] = (open[k] or 0) + o.aantal - (o.geleverd or 0)
  end
  local regels, nieuw = {}, {}
  for _, t in ipairs(tekorten) do
    local k = sleutel(t.doel, t.item, t.kwaliteit)
    local r = { doel = t.doel, item = t.item, kwaliteit = t.kwaliteit, aantal = t.aantal }
    if open[k] then r.stand, r.aantal = "onderweg", open[k]
    elseif not t.route then r.stand = "geen_route"
    elseif automatisch == false then r.stand = "uit"
    -- Wat net geleverd is kan nog in de grijparm zitten: daarom eerst een ronde wachten.
    elseif geheugen[k] then r.stand = "bestel"
    else r.stand, nieuw[k] = "wacht", true end
    regels[#regels + 1] = r
  end
  return regels, nieuw
end

return M
