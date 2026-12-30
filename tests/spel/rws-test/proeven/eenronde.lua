return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    H.bron(t, 0, "stock", { ["iron-plate"] = 200 })
    H.sl("instelling", "rondes", 1)
    H.sl("bestel", t.uit[1].kist, "iron-plate", 20)
  end,
  tik = function(H, p, tick)
    if tick < 9000 then return false end
    local a, b = H.tel(p.t.uit[1].kist), H.tel(p.t.reject.kist)
    H.meld(a >= 20 and b == 0, "eenronde", "klant=" .. a .. " reject=" .. b)
    return true
  end,
}
