-- Draaien met draai-weg.sh: de mod met het product wordt na het aanmaken verwijderd.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    H.bron(t, 0, "stock", { ["rws-weg-plaat"] = 20, ["iron-plate"] = 20 })
    H.sl("regel", t.uit[1].kist, "rws-weg-plaat", 5, 10)
    H.sl("bestel", t.uit[1].kist, "rws-weg-plaat", 5)
    H.sl("bestel", t.uit[1].kist, "iron-plate", 5)
  end,
  tik = function(H, p, tick)
    if tick < 3000 then return false end
    local n = H.tel(p.t.uit[1].kist)
    H.meld(n >= 5, "mod-verwijderd", "ijzer=" .. n .. " open=" .. #H.sl("status").orders)
    return true
  end,
}
