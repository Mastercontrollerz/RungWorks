return {
  opzet = function(H, p)
    p.m = H.depot()
    p.m.insert({ name = "iron-plate", count = 1000 }); p.m.insert({ name = "wood", count = 1000 })
    p.banden = {}
    for i = 1, 6 do
      p.banden[i] = H.poortband("b", i, "uit", 20)
      H.dp("stel_poort", p.m, "b", i, "bestelling")
    end
    H.dp("bestel", p.m, "iron-plate", 207, 3)
  end,
  tik = function(H, p, tick)
    if tick < 900 then return false end
    local n, gebruikt = H.op_banden(p.banden, "iron-plate"), 0
    for _, b in ipairs(p.banden) do if H.op_banden({ b }) > 0 then gebruikt = gebruikt + 1 end end
    H.meld(n == 207 and H.tel(p.m, "iron-plate") == 793, "depot-bestelling-precies", n .. " / " .. H.tel(p.m, "iron-plate"))
    H.meld(gebruikt == 3 and H.op_banden(p.banden, "wood") == 0, "depot-bestelling-drie-banden", tostring(gebruikt))
    H.meld(#H.dp("status", p.m).orders == 0, "depot-bestelling-klaar")
    return true
  end,
}
