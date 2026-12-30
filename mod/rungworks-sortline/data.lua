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

data:extend({ { type = "custom-event", name = "rungworks-sortline-aankomst" } })
