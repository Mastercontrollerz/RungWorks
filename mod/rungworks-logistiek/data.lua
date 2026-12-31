local ICOON = "__base__/graphics/icons/radar.png"
data:extend({
  { type = "custom-input", name = "rungworks-logistiek-menu", key_sequence = "CONTROL + SHIFT + L" },
  { type = "shortcut", name = "rungworks-logistiek-menu", action = "lua",
    associated_control_input = "rungworks-logistiek-menu",
    icon = ICOON, icon_size = 64, small_icon = ICOON, small_icon_size = 64 },
})
