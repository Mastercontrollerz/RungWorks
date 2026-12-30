return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = -2 } } })
    p.t = t
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 300 })
    H.sl("regel", t.uit[1].kist, "iron-plate", 50, 100)
    H.sl("regel", t.uit[2].kist, "iron-plate", 50, 100)
  end,
  tik = function(H, p, tick)
    if tick == 200 then
      H.sl("wijs_toe", "wis", { p.t.uit[1].kist })
      p.t.uit[2].splitter.destroy({ raise_destroy = true })
    end
    if tick == 3000 then p.s3 = H.tel(p.stock) end
    if tick < 9000 then return false end
    local orders = H.sl("status").orders
    H.meld(p.s3 == H.tel(p.stock), "gewist-niets-meer-uit-stock", p.s3 .. " -> " .. H.tel(p.stock))
    H.meld(#orders == 1, "gewist-alleen-bewaarde-kist-houdt-order", "open=" .. #orders)
    return true
  end,
}
