local ICOON = "__base__/graphics/icons/steel-chest.png"

-- Het gebouw: een kist van 26 x 8 (of 8 x 26). De aansluitingen liggen op de buitenste rij binnenin.
local function magazijn(naam, breed, hoog)
  local c = table.deepcopy(data.raw.container["steel-chest"])
  c.name = naam
  c.inventory_size = 65535
  c.inventory_type = "with_filters_and_bar"
  c.max_health = 2000
  c.minable = { mining_time = 2, result = naam }
  c.fast_replaceable_group, c.next_upgrade = nil, nil
  c.collision_box = { { -breed / 2 + 0.2, -hoog / 2 + 0.2 }, { breed / 2 - 0.2, hoog / 2 - 0.2 } }
  c.selection_box = { { -breed / 2, -hoog / 2 }, { breed / 2, hoog / 2 } }
  c.drawing_box_vertical_extension = 0
  -- Voorlopige tekening: de stalen kist uitgerekt over het hele gebouw.
  local laag = { filename = "__base__/graphics/entity/steel-chest/steel-chest.png", width = 64, height = 80, priority = "extra-high" }
  local lagen = {}
  local stap = 2
  for x = -breed / 2 + 1, breed / 2 - 1, stap do
    for y = -hoog / 2 + 1, hoog / 2 - 1, stap do
      local l = table.deepcopy(laag); l.shift = { x, y }; l.scale = 1
      lagen[#lagen + 1] = l
    end
  end
  c.picture = { layers = lagen }
  data:extend({
    c,
    { type = "item", name = naam, icon = ICOON, subgroup = "storage", order = "z[rungworks]-" .. naam,
      stack_size = 5, place_result = naam },
    { type = "recipe", name = naam, enabled = true, energy_required = 5,
      ingredients = { { type = "item", name = "iron-plate", amount = 50 }, { type = "item", name = "electronic-circuit", amount = 10 } },
      results = { { type = "item", name = naam, amount = 1 } } },
  })
end
magazijn("rungworks-depot-magazijn", 26, 8)
magazijn("rungworks-depot-magazijn-staand", 8, 26)
data.raw.container["rungworks-depot-magazijn"].additional_pastable_entities = { "rungworks-depot-magazijn-staand" }
data.raw.container["rungworks-depot-magazijn-staand"].additional_pastable_entities = { "rungworks-depot-magazijn" }

-- Een aansluiting is een loader die het script neerzet en weghaalt.
local poort = table.deepcopy(data.raw["loader-1x1"]["loader-1x1"])
poort.name = "rungworks-depot-poort"
poort.speed = data.raw["transport-belt"]["express-transport-belt"].speed
poort.minable, poort.fast_replaceable_group, poort.next_upgrade = nil, nil, nil
poort.selectable_in_game = false
poort.flags = { "not-blueprintable", "not-deconstructable", "placeable-off-grid" }
data:extend({
  poort,
  { type = "item", name = "rungworks-depot-niets", hidden = true,
    icon = "__base__/graphics/icons/signal/signal_red.png", stack_size = 1 },
  { type = "custom-event", name = "rungworks-depot-tekort" },
})
