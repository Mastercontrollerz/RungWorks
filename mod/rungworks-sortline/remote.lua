-- Interface voor andere mods (PLC, Depot) en voor de automatische proeven.
local werk = require("spel.werk")
local ring = require("spel.ring")
local aanduiden = require("spel.aanduiden")

remote.add_interface("rungworks-sortline", {
  versie = function() return 1 end,
  aanduiden = function(e, rol) ring.duid_aan(e, rol) end,
  rol = function(e) return ring.rol(e) end,
  duid_ring = function(e) return aanduiden.duid_ring(e) end,
  wijs_toe = function(modus, entities) return aanduiden.wijs_toe(modus, entities) end,
  koppel_uitgang = function(splitter, kist, rol) return werk.koppel_uitgang(splitter, kist, rol) end,
  bron = function(kist, arm, rol) werk.bron(kist, arm, rol) end,
  meld_aanbod = function(kist, arm) werk.bron(kist, arm, "stock") end,
  regel = function(kist, item, min, max, kwaliteit) return werk.regel(kist, item, min, max, kwaliteit) end,
  bestel = function(kist, item, aantal, kwaliteit) return werk.bestel(kist, item, aantal, kwaliteit) end,
  -- "vulgrens" (0.1 tot 0.95) of "rondes" (1 tot 20).
  instelling = function(naam, waarde) return werk.instelling(naam, waarde) end,
  status = function()
    return {
      orders = storage.s.orders, opRing = storage.s.opRing, gesloten = storage.gesloten,
      capaciteit = ring.capaciteit(), storingen = storage.storingen,
    }
  end,
  -- Heeft deze kist een ontvangstuitgang op de ring?
  klant = function(kist)
    for _, u in pairs(storage.uitgangen) do
      if u.rol == "klant" and u.kist == kist and u.splitter.valid then return true end
    end
    return false
  end,
  get_events = function() return { aankomst = "rungworks-sortline-aankomst", storing = "rungworks-sortline-storing" } end,
})
