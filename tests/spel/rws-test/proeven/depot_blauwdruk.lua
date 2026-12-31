-- Een blauwdruk van een ingesteld magazijn bouwt een magazijn met dezelfde instellingen.
return {
  opzet = function(H, p)
    local m = H.depot()
    H.dp("stel_poort", m, "a", 3, "in_product", "wood"); H.dp("stel_poort", m, "b", 7, "uit_product", "iron-plate")
    H.dp("grens", m, "wood", 100, 400)
    local inv = game.create_inventory(1)
    local bp = inv[1]; bp.set_stack({ name = "blueprint" })
    local mapping = bp.create_blueprint({ surface = m.surface, force = m.force, area = { { -14, -5 }, { 14, 5 } } })
    H.dp("blauwdruk", bp, mapping)
    local spoken = bp.build_blueprint({ surface = m.surface, force = m.force, position = { 0, 25 } })
    for _, g in pairs(spoken) do
      if g.valid and g.ghost_name == "rungworks-depot-magazijn" then
        local _, e = g.revive({ raise_revive = true })
        p.kopie = e
      end
    end
    inv.destroy()
  end,
  tik = function(H, p, tick)
    if tick < 20 then return false end
    local s = p.kopie and H.dp("status", p.kopie)
    H.meld(s and s.poorten.a3.item == "wood" and s.poorten.b7.item == "iron-plate" and H.poorten(p.kopie) == 4
      and s.overzicht[1].max == 400, "depot-blauwdruk", s and tostring(H.poorten(p.kopie)) or "geen kopie")
    return true
  end,
}
