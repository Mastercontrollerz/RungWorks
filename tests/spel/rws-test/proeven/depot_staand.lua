return {
  opzet = function(H, p)
    p.m = H.depot(true)
    p.m.insert({ name = "wood", count = 500 })
    p.in_ = H.poortband("a", 5, "in", 2, true); p.uit = H.poortband("b", 20, "uit", 20, true)
    H.dp("stel_poort", p.m, "a", 5, "in"); H.dp("stel_poort", p.m, "b", 20, "uit_product", "wood")
  end,
  tik = function(H, p, tick)
    if tick < 300 then H.voer(p.in_, "iron-plate") end
    if tick < 900 then return false end
    H.meld(H.tel(p.m, "iron-plate") > 50 and H.op_banden({ p.uit }, "wood") > 100, "depot-staand", H.tel(p.m, "iron-plate") .. " / " .. H.op_banden({ p.uit }, "wood"))
    return true
  end,
}
