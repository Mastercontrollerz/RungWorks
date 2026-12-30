local proef = require("proeven." .. require("keuze"))
local H = require("hulp")

script.on_init(function() storage.p = {}; proef.opzet(H, storage.p) end)
if proef.luister then script.on_event(proef.luister, function(e) proef.gebeurtenis(storage.p, e) end) end
script.on_event(defines.events.on_tick, function(e)
  if not storage.klaar and proef.tik(H, storage.p, e.tick) then storage.klaar = true end
end)
