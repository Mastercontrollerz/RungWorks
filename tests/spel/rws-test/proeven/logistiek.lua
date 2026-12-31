-- Een magazijn met een tekort wordt zonder verdere instellingen via de ring bijgevuld.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -2 } } })
    p.t = t
    t.uit[1].kist.destroy()
    p.m = H.bouw("rungworks-depot-magazijn", 0, -11, defines.direction.north, { raise_built = true })
    H.sl("koppel_uitgang", t.uit[1].splitter, p.m, "klant")
    H.bron(t, 0, "stock", { wood = 400 })
    H.dp("grens", p.m, "wood", 50, 100)
  end,
  tik = function(H, p, tick)
    if tick < 7000 then return false end
    local n = H.tel(p.m, "wood")
    H.meld(n >= 100 and n <= 110, "logistiek-bijvullen", tostring(n))
    H.meld(#H.sl("status").orders == 0, "logistiek-geen-dubbele", tostring(#H.sl("status").orders))
    return true
  end,
}
