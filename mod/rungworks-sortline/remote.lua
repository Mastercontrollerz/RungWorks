-- Interface voor andere mods (PLC, Depot) en voor de automatische proeven.
local werk = require("spel.werk")
local ring = require("spel.ring")

remote.add_interface("rungworks-sortline", {
  versie = function() return 1 end,
  aanduiden = function(e, rol) ring.duid_aan(e, rol) end,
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
  get_events = function() return { aankomst = "rungworks-sortline-aankomst" } end,
})
