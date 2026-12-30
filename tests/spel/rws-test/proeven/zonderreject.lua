return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } }, zonder_reject = true })
    p.t = t
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 600 })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 40)
  end,
  tik = function(H, p, tick)
    if tick < 3000 then return false end
    H.meld(H.tel(p.stock) == 600, "zonderreject-geen-inductie", "stock=" .. H.tel(p.stock))
    return true
  end,
}
