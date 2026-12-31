-- Een vernield magazijn laat een geest achter die de instellingen bewaart.
return {
  opzet = function(H, p)
    local m = H.depot()
    m.force.create_ghost_on_entity_death = true
    H.dp("stel_poort", m, "a", 3, "in")
    -- De stroompalen van de opstelling staan door het gebouw heen; die moeten weg om te kunnen herbouwen.
    for _, paal in pairs(m.surface.find_entities_filtered({ name = "substation" })) do paal.destroy() end
    m.die()
  end,
  tik = function(H, p, tick)
    if tick < 5 then return false end
    if not p.nieuw then
      local g = game.surfaces[1].find_entities_filtered({ ghost_name = "rungworks-depot-magazijn" })[1]
      if g then local _, e = g.revive({ raise_revive = true }); p.nieuw = e end
      if not p.nieuw then
        H.meld(false, "depot-herbouw", "geen geest"); return true
      end
      return false
    end
    local s = H.dp("status", p.nieuw)
    H.meld(s.poorten.a3 ~= nil and H.poorten(p.nieuw) == 1, "depot-herbouw", tostring(H.poorten(p.nieuw)))
    return true
  end,
}
