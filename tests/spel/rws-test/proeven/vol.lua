return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = 2 } } })
    p.t = t
    local kist = t.uit[1].kist
    kist.get_inventory(defines.inventory.chest).set_bar(2) -- een vak: 100 platen
    kist.insert({ name = "iron-plate", count = 90 })
    H.bron(t, 0, "stock", { ["iron-plate"] = 500 })
    H.sl("bestel", kist, "iron-plate", 50)
    H.sl("bestel", t.uit[2].kist, "iron-plate", 30)
  end,
  tik = function(H, p, tick)
    if tick < 9000 then return false end
    local a, b = H.tel(p.t.uit[1].kist), H.tel(p.t.uit[2].kist)
    H.meld(a == 100 and b >= 30 and b <= 33, "vol", a .. "/" .. b)
    return true
  end,
}
