-- Verdwijnt het magazijn terwijl er een bestelling openstaat, dan vervalt die zonder fouten.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -2 } } })
    t.uit[1].kist.destroy()
    p.m = H.bouw("rungworks-depot-magazijn", 0, -11, defines.direction.north, { raise_built = true })
    H.sl("koppel_uitgang", t.uit[1].splitter, p.m, "klant")
    H.dp("grens", p.m, "wood", 50, 100)
  end,
  tik = function(H, p, tick)
    if tick == 900 then
      H.meld(#H.sl("status").orders == 1, "logistiek-bestelt-zonder-aanbod", tostring(#H.sl("status").orders))
      p.m.destroy({ raise_destroy = true })
    end
    if tick == 2000 then
      H.meld(#H.sl("status").orders == 0, "logistiek-magazijn-weg", tostring(#H.sl("status").orders))
      return true
    end
    return false
  end,
}
