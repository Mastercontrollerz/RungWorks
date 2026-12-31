-- Draaien met draai-weg.sh depot_weg_mod
return {
  opzet = function(H, p)
    p.m = H.depot()
    p.m.insert({ name = "rws-weg-plaat", count = 50 }); p.m.insert({ name = "iron-plate", count = 500 })
    H.dp("stel_poort", p.m, "a", 1, "uit_product", "rws-weg-plaat")
    H.dp("grens", p.m, "rws-weg-plaat", 5, 10)
    p.band = H.poortband("b", 1, "uit", 20)
    H.dp("stel_poort", p.m, "b", 1, "bestelling")
    H.dp("bestel", p.m, "rws-weg-plaat", 5, 1); H.dp("bestel", p.m, "iron-plate", 37, 1)
  end,
  tik = function(H, p, tick)
    if tick < 1200 then return false end
    local s = H.dp("status", p.m)
    H.meld(#s.orders == 0 and s.poorten.a1 == nil and H.op_banden({ p.band }, "iron-plate") >= 37, "depot-mod-verwijderd",
      "orders=" .. #s.orders .. " ijzer=" .. H.op_banden({ p.band }, "iron-plate"))
    return true
  end,
}
