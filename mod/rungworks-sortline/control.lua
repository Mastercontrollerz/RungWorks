local werk = require("spel.werk")
require("remote")

local function init()
  werk.init()
end

script.on_init(init)
script.on_configuration_changed(init)
script.on_event(defines.events.on_tick, function(e)
  if e.tick % 2 == 0 then werk.tik() end
end)
