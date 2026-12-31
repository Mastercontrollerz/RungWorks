local depot = require("spel.depot")
local menu = require("gui.menu")
require("remote")

local function init()
  depot.init()
  storage.gui = storage.gui or {}
end

script.on_init(init)
script.on_configuration_changed(function()
  init()
  depot.schoon()
end)

local filter = {}
for _, naam in ipairs({ "rungworks-depot-magazijn", "rungworks-depot-magazijn-staand" }) do
  filter[#filter + 1] = { filter = "name", name = naam }
end
local function gebouwd(e) depot.bouw(e.entity) end
for _, gebeurtenis in ipairs({ "on_built_entity", "on_robot_built_entity", "on_space_platform_built_entity",
  "script_raised_built", "script_raised_revive" }) do
  script.on_event(defines.events[gebeurtenis], gebouwd, filter)
end

local function gemijnd(e) depot.ruim_op(e.entity.unit_number, e.buffer) end
for _, gebeurtenis in ipairs({ "on_player_mined_entity", "on_robot_mined_entity", "on_space_platform_mined_entity",
  "on_entity_died", "script_raised_destroy" }) do
  script.on_event(defines.events[gebeurtenis], gemijnd, filter)
end
script.on_event(defines.events.on_object_destroyed, function(e)
  if e.type == defines.target_type.entity then depot.ruim_op(e.useful_id) end
end)

script.on_event(defines.events.on_tick, function(e)
  depot.tik(e.tick)
  if e.tick % 60 == 7 then
    for _, speler in pairs(game.connected_players) do menu.ververs(speler) end
  end
end)

script.on_event(defines.events.on_gui_opened, function(e)
  if e.entity and e.entity.valid then menu.geopend(game.get_player(e.player_index), e.entity) end
end)
script.on_event(defines.events.on_gui_click, function(e)
  if e.element.valid and e.element.tags.rwd then menu.klik(game.get_player(e.player_index), e.element) end
end)
script.on_event(defines.events.on_gui_closed, function(e)
  if e.element and e.element.valid and e.element.name == "rwd_menu" then e.element.destroy() end
end)
