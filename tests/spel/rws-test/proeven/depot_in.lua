return {
  opzet = function(H, p)
    p.m = H.depot()
    p.aan = H.poortband("a", 1, "in"); p.onder = H.poortband("b", 24, "in"); p.uit = H.poortband("a", 4, "in")
    H.dp("stel_poort", p.m, "a", 1, "in"); H.dp("stel_poort", p.m, "b", 24, "in")
    p.aantal = H.poorten(p.m)
  end,
  tik = function(H, p, tick)
    if tick < 300 then H.voer(p.aan, "iron-plate"); H.voer(p.onder, "copper-plate"); H.voer(p.uit, "wood") end
    if tick < 600 then return false end
    local fe, cu = H.tel(p.m, "iron-plate"), H.tel(p.m, "copper-plate")
    H.meld(fe > 50 and cu > 50, "depot-in-beide-zijden", fe .. " / " .. cu)
    H.meld(H.tel(p.m, "wood") == 0 and p.aantal == 2, "depot-uitgeschakelde-aansluiting-neemt-niets", "poorten=" .. p.aantal)
    return true
  end,
}
