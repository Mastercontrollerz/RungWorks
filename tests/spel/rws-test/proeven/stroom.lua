-- Met "stroom" aan werkt de sorter alleen met een aandrijfkast onder stroom; zonder werk zakt het verbruik.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -2 } } })
    p.t = t
    H.bron(t, 0, "stock", { ["iron-plate"] = 500 })
    H.sl("instelling", "stroom", 1)
    H.sl("bestel", t.uit[1].kist, "iron-plate", 20)
  end,
  tik = function(H, p, tick)
    if tick == 600 then
      H.meld(H.tel(p.t.uit[1].kist) == 0, "stroom-zonder-kast", tostring(H.tel(p.t.uit[1].kist)))
      p.kast = H.bouw("rungworks-sortline-aandrijving", -30, -10, defines.direction.north, { raise_built = true })
    end
    if tick == 700 then p.werkt = p.kast.power_usage end
    if tick == 5000 then
      H.meld(H.tel(p.t.uit[1].kist) >= 20, "stroom-met-kast", tostring(H.tel(p.t.uit[1].kist)))
      -- Na de levering ligt er niets meer te wachten: ecostand, een tiende.
      p.rust = p.kast.power_usage
      H.meld(p.werkt > 0 and p.rust > 0 and p.rust < p.werkt / 5, "stroom-eco", p.werkt .. " / " .. p.rust)
      H.sl("instelling", "eco", 0)
    end
    if tick == 5100 then
      H.meld(p.kast.power_usage == p.werkt, "stroom-eco-uit", p.kast.power_usage .. " / " .. p.werkt)
      return true
    end
    return false
  end,
}
