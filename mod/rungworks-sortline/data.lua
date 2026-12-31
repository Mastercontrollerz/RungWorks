-- Een item dat nooit op een band ligt. Met dit item als filter laat een uitgang niets door.
data:extend({
  {
    type = "item", name = "rungworks-sortline-niets", hidden = true,
    icon = "__base__/graphics/icons/signal/signal_red.png", stack_size = 1,
  },
})

-- Onzichtbaar aanknopingspunt voor de draad waarmee een invoerpoort geschakeld wordt.
data:extend({
  {
    type = "electric-pole", name = "rungworks-sortline-poort", hidden = true,
    icon = "__base__/graphics/icons/signal/signal_red.png",
    flags = { "placeable-off-grid", "not-on-map", "not-blueprintable", "not-deconstructable" },
    selectable_in_game = false, collision_mask = { layers = {} },
    maximum_wire_distance = 2, supply_area_distance = 0.5, draw_copper_wires = false, draw_circuit_wires = false,
    connection_points = { { wire = { red = { 0, 0 } }, shadow = { red = { 0, 0 } } } },
    pictures = { direction_count = 1, filename = "__core__/graphics/empty.png", width = 1, height = 1 },
  },
})

data:extend({
  { type = "custom-event", name = "rungworks-sortline-aankomst" },
  { type = "custom-event", name = "rungworks-sortline-storing" },
})

local ICOON = "__base__/graphics/icons/express-splitter.png"
data:extend({
  {
    type = "selection-tool", name = "rungworks-sortline-aanduider", icon = ICOON, stack_size = 1,
    hidden = true, flags = { "only-in-cursor", "spawnable", "not-stackable" },
    select = { border_color = { 0.2, 0.9, 0.2 }, mode = { "buildable-type", "same-force" }, cursor_box_type = "entity" },
    alt_select = { border_color = { 0.9, 0.3, 0.2 }, mode = { "buildable-type", "same-force" }, cursor_box_type = "not-allowed" },
  },
  {
    type = "custom-input", name = "rungworks-sortline-menu", key_sequence = "CONTROL + SHIFT + S",
  },
  {
    type = "shortcut", name = "rungworks-sortline-menu", action = "lua",
    associated_control_input = "rungworks-sortline-menu",
    icon = ICOON, icon_size = 64, small_icon = ICOON, small_icon_size = 64,
  },
})

-- De aandrijfkast: levert de stroom voor de ring als die instelling aanstaat.
local KAST = "rungworks-sortline-aandrijving"
local kast = table.deepcopy(data.raw["electric-energy-interface"]["electric-energy-interface"])
kast.name = KAST
kast.hidden, kast.hidden_in_factoriopedia = false, false
kast.minable = { mining_time = 0.5, result = KAST }
kast.fast_replaceable_group, kast.next_upgrade = nil, nil
kast.energy_source = { type = "electric", usage_priority = "secondary-input", buffer_capacity = "20kJ", input_flow_limit = "10MW" }
kast.energy_production, kast.energy_usage, kast.gui_mode = "0W", "0W", "none"
data:extend({
  kast,
  { type = "item", name = KAST, icon = "__base__/graphics/icons/accumulator.png", subgroup = "belt",
    order = "z[rungworks]-aandrijving", stack_size = 10, place_result = KAST },
  { type = "recipe", name = KAST, enabled = true, energy_required = 2,
    ingredients = { { type = "item", name = "iron-gear-wheel", amount = 10 }, { type = "item", name = "electronic-circuit", amount = 5 } },
    results = { { type = "item", name = KAST, amount = 1 } } },
})
