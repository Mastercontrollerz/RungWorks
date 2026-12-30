return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    local k = t.uit[1].kist
    k.get_inventory(defines.inventory.chest).set_bar(2); k.insert({ name = "copper-plate", count = 100 })
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 300 })
    H.sl("regel", k, "iron-plate", 50, 100)
  end,
  tik = function(H, p, tick)
    if tick < 9000 then return false end
    H.meld(H.tel(p.stock) == 300 and H.tel(p.t.reject.kist) == 0, "kistvol", "stock=" .. H.tel(p.stock))
    return true
  end,
}
