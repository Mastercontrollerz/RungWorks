return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 500 })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 100)
  end,
  tik = function(H, p, tick)
    if tick == 600 then
      p.onderweg = H.op_ring(p.t, "iron-plate")
      game.server_save("rws-laad")
    end
    if tick < 6000 then return false end
    local n = H.tel(p.t.uit[1].kist)
    H.meld(p.onderweg > 0 and n >= 100 and n <= 103, "laden", "op de ring bij opslaan=" .. p.onderweg .. " geleverd=" .. n)
    return true
  end,
}
