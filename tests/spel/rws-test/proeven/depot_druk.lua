-- Zwaarste geval: 24 banden in, 24 bestel-aansluitingen die wachten op iets dat er niet is, en veel soorten in voorraad.
return {
  opzet = function(H, p)
    p.m = H.depot()
    for _, naam in ipairs({ "wood", "coal", "stone", "iron-ore", "copper-ore", "steel-plate", "iron-gear-wheel", "copper-cable" }) do
      p.m.insert({ name = naam, count = 50000 })
    end
    p.banden = {}
    for i = 1, 24 do
      p.banden[i] = H.poortband("a", i, "in", 1)
      H.dp("stel_poort", p.m, "a", i, "in")
      H.poortband("b", i, "uit", 20)
      H.dp("stel_poort", p.m, "b", i, "bestelling")
    end
    H.dp("bestel", p.m, "iron-plate", 1000000, 24)
  end,
  tik = function(H, p, tick)
    for i = 1, 24 do H.voer(p.banden[i], "copper-plate") end
    if tick == 1500 then p.cu = H.tel(p.m, "copper-plate"); H.meld(p.cu > 10000, "depot-druk", "koper=" .. p.cu) end
    return tick >= 1500
  end,
}
