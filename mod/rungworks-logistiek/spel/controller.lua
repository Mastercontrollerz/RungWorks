-- Leest de magazijnen en de sorter uit, en bestelt tekorten. Alles loopt via de remote-interfaces.
local P = require("core.plan")

local M = {}

function M.init()
  storage.geheugen = storage.geheugen or {}
  storage.regels = storage.regels or {}
  if storage.automatisch == nil then storage.automatisch = true end
end

local function sorter() return remote.interfaces["rungworks-sortline"] ~= nil end

function M.ronde()
  local orders = sorter() and remote.call("rungworks-sortline", "status").orders or {}
  local tekorten, magazijnen = {}, {}
  for _, m in ipairs(remote.call("rungworks-depot", "magazijnen")) do
    local doel = tostring(m.unit_number)
    magazijnen[doel] = m
    local route = sorter() and remote.call("rungworks-sortline", "klant", m)
    for _, r in ipairs(remote.call("rungworks-depot", "status", m).overzicht) do
      if r.status == "tekort" then
        tekorten[#tekorten + 1] = { doel = doel, item = r.item, kwaliteit = r.kwaliteit, aantal = r.tekort, route = route }
      end
    end
  end
  local regels, geheugen = P.beslis(tekorten, orders, storage.geheugen, storage.automatisch)
  storage.geheugen = geheugen
  for _, r in ipairs(regels) do
    r.magazijn = magazijnen[r.doel]
    if r.stand == "bestel" then
      remote.call("rungworks-sortline", "bestel", r.magazijn, r.item, r.aantal, r.kwaliteit)
      r.stand = "onderweg"
    end
  end
  storage.regels = regels
end

return M
