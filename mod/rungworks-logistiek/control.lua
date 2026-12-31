local controller = require("spel.controller")
local menu = require("gui.menu")

local function init()
  controller.init()
  storage.gui = storage.gui or {}
end
script.on_init(init)
script.on_configuration_changed(init)

script.on_nth_tick(300, function()
  controller.ronde()
  for _, speler in pairs(game.connected_players) do menu.ververs(speler) end
end)

local function wissel(e)
  local speler = game.get_player(e.player_index)
  if speler.gui.screen["rwl_menu"] then menu.sluit(speler) else menu.open(speler) end
end
script.on_event(defines.events.on_lua_shortcut, function(e)
  if e.prototype_name == "rungworks-logistiek-menu" then wissel(e) end
end)
script.on_event("rungworks-logistiek-menu", wissel)
script.on_event(defines.events.on_gui_click, function(e)
  if e.element.valid and e.element.tags.rwl then menu.klik(game.get_player(e.player_index), e.element) end
end)
script.on_event(defines.events.on_gui_closed, function(e)
  if e.element and e.element.valid and e.element.name == "rwl_menu" then e.element.destroy() end
end)
