return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    p.stock = H.bron(t, 4, "stock", { ["iron-plate"] = 500 })
    p.reject = H.bron(t, -2, "reject", { ["iron-plate"] = 30 })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 50)
  end,
  tik = function(H, p, tick)
    if tick < 6000 then return false end
    local uit_stock, over = 500 - H.tel(p.stock), H.tel(p.reject)
    H.meld(over == 0 and uit_stock >= 20 and uit_stock <= 23, "rejecteerst", "reject over=" .. over .. " uit stock=" .. uit_stock)
    return true
  end,
}
