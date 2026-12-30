return {
  luister = "rungworks-sortline-storing",
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 5)
    H.bron(t, 0, "stock", {})
    p.codes = {}
  end,
  gebeurtenis = function(p, e) p.codes[e.code] = (p.codes[e.code] or 0) + 1 end,
  tik = function(H, p, tick)
    if tick < 600 then return false end
    H.meld(p.codes.geen_aanbod == 1, "meldstoring", serpent.line(p.codes))
    return true
  end,
}
