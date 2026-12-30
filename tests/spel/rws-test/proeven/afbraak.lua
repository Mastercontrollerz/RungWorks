return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = 2 } } })
    p.t = t
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 500 })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 100)
    H.sl("bestel", t.uit[2].kist, "iron-plate", 40)
  end,
  tik = function(H, p, tick)
    if tick == 300 then p.t.uit[1].kist.destroy({ raise_destroy = true }) end
    if tick == 600 then
      for i = 1, p.t.ring[40].get_max_transport_line_index() do p.t.ring[40].get_transport_line(i).clear() end
    end
    if tick == 3000 then p.s3 = H.tel(p.stock) end
    if tick == 6000 then
      p.s6 = H.tel(p.stock)
      p.b = H.tel(p.t.uit[2].kist)
      p.gesloten = H.sl("status").gesloten
      p.t.ring[40].destroy({ raise_destroy = true })
    end
    if tick < 6300 then return false end
    local s = H.sl("status")
    local codes = {}
    for _, st in ipairs(s.storingen) do codes[st.code] = true end
    H.meld(p.b >= 40, "afbraak-andere-levering-gaat-door", tostring(p.b))
    H.meld(p.s3 == p.s6, "afbraak-niets-meer-voor-weg", p.s3 .. " -> " .. p.s6)
    H.meld(codes.toestel_weg == true, "afbraak-storing-toestel", serpent.line(codes))
    H.meld(p.gesloten == true and s.gesloten == false and codes.ring_open == true, "afbraak-ring-open", tostring(s.gesloten))
    return true
  end,
}
