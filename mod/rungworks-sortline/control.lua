local werk = require("spel.werk")
local aanduiden = require("spel.aanduiden")
local menu = require("gui.menu")
require("remote")

local function init()
  werk.init()
  storage.gui = storage.gui or {}
end

script.on_init(init)
script.on_configuration_changed(function()
  init()
  werk.schoon()
end)
script.on_event(defines.events.on_tick, function(e)
  if e.tick % 2 == 0 then werk.tik() end
  if e.tick % 60 == 1 then
    for _, speler in pairs(game.connected_players) do menu.ververs(speler) end
  end
end)

local function wissel(e)
  local speler = game.get_player(e.player_index)
  if speler.gui.screen["rws_menu"] then menu.sluit(speler) else menu.open(speler) end
end

script.on_event(defines.events.on_lua_shortcut, function(e)
  if e.prototype_name == "rungworks-sortline-menu" then wissel(e) end
end)
script.on_event("rungworks-sortline-menu", wissel)

script.on_event(defines.events.on_gui_click, function(e)
  if e.element.valid and e.element.tags.rws then menu.klik(game.get_player(e.player_index), e.element) end
end)

script.on_event(defines.events.on_gui_closed, function(e)
  if e.element and e.element.valid and e.element.name == "rws_menu" then e.element.destroy() end
end)

local function geselecteerd(e, wissen)
  if e.item ~= menu.GEREEDSCHAP then return end
  local speler = game.get_player(e.player_index)
  local modus = wissen and "wis" or menu.modus(speler)
  if not modus then return menu.open(speler, "aanduiden") end
  local ok, reden = aanduiden.wijs_toe(modus, e.entities)
  if ok then
    speler.print({ "rungworks-sortline.aangeduid", { "rungworks-sortline.modus_" .. modus } })
  else
    speler.print({ "rungworks-sortline.reden_" .. reden })
  end
end

script.on_event(defines.events.on_player_selected_area, function(e) geselecteerd(e, false) end)
script.on_event(defines.events.on_player_alt_selected_area, function(e) geselecteerd(e, true) end)
