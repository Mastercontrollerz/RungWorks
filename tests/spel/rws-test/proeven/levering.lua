return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = -2 }, { x = 4 } } })
    p.t = t
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 500, ["iron-gear-wheel"] = 100 })
    H.sl("bestel", t.uit[3].kist, "iron-plate", 100)
  end,
  tik = function(H, p, tick)
    if tick < 6000 then return false end
    local u = p.t.uit
    local a, b, c = H.tel(u[1].kist), H.tel(u[2].kist), H.tel(u[3].kist)
    H.meld(a == 0 and b == 0 and c >= 100 and c <= 103, "levering", a .. "/" .. b .. "/" .. c)
    H.meld(H.tel(p.stock) == 500 - c - H.op_ring(p.t, "iron-plate") - (c - H.tel(u[3].kist)), "levering-niets-kwijt",
      "stock=" .. H.tel(p.stock) .. " ring=" .. H.op_ring(p.t, "iron-plate"))
    H.meld(#H.sl("status").orders == 0, "levering-order-klaar", "open=" .. #H.sl("status").orders)
    return true
  end,
}
