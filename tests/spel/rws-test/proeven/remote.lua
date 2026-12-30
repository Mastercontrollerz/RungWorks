return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    H.bron(t, 0, "stock", { ["iron-plate"] = 100 })
    p.id = H.sl("bestel", t.uit[1].kist, "iron-plate", 5)
    p.aankomst = 0
  end,
  luister = "rungworks-sortline-aankomst",
  gebeurtenis = function(p, e) p.aankomst = p.aankomst + e.aantal end,
  tik = function(H, p, tick)
    if tick < 3000 then return false end
    H.meld(H.sl("versie") == 1 and p.id == 1 and p.aankomst == 5, "remote", "aangekomen=" .. p.aankomst)
    return true
  end,
}
