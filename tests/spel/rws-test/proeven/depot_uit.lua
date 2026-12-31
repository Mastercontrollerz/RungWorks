return {
  opzet = function(H, p)
    p.m = H.depot()
    p.m.insert({ name = "wood", count = 500 }); p.m.insert({ name = "iron-plate", count = 500 })
    p.een = H.poortband("b", 3, "uit", 20); p.niet = H.poortband("b", 4, "uit", 20); p.later = H.poortband("a", 7, "uit", 20)
    H.dp("stel_poort", p.m, "b", 3, "uit_product", "iron-plate")
    H.dp("stel_poort", p.m, "a", 7, "uit_product", "wood")
  end,
  tik = function(H, p, tick)
    if tick == 900 then
      p.hout = H.op_banden({ p.later }, "wood")
      H.dp("stel_poort", p.m, "a", 7, nil)
      p.na = H.poorten(p.m)
    end
    if tick < 1200 then return false end
    local fe = H.op_banden({ p.een }, "iron-plate")
    H.meld(fe > 100 and H.op_banden({ p.een }, "wood") == 0 and H.op_banden({ p.niet }) == 0, "depot-uit-vast-product", "ijzer=" .. fe)
    H.meld(p.hout > 100 and p.na == 1, "depot-uitschakelen", "hout=" .. p.hout .. " poorten=" .. p.na)
    local totaal = H.tel(p.m, "iron-plate") + H.tel(p.m, "wood") + H.op_banden({ p.een, p.later })
    H.meld(totaal >= 996 and totaal <= 1000, "depot-niets-bijgemaakt", tostring(totaal))
    return true
  end,
}
