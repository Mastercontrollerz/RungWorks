return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = 2 } } })
    p.t = t
    H.bron(t, 0, "stock", { ["iron-plate"] = 500 })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 40)
    H.sl("bestel", t.uit[2].kist, "iron-plate", 60)
  end,
  tik = function(H, p, tick)
    if tick < 6000 then return false end
    local a, b = H.tel(p.t.uit[1].kist), H.tel(p.t.uit[2].kist)
    H.meld(a >= 40 and a <= 43 and b >= 60 and b <= 63, "tweedoelen", a .. "/" .. b)
    return true
  end,
}
