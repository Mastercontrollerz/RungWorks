return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = 2, rol = "reject" } } })
    p.t = t
    H.sl("bestel", t.uit[1].kist, "nutrients", 5)
  end,
  tik = function(H, p, tick)
    if tick == 10 then
      p.t.ring[1].get_transport_line(1).insert_at_back({ name = "nutrients", count = 1, spoil_percent = 0.999 })
      p.t.ring[1].get_transport_line(1).clear()
      p.t.ring[1].get_transport_line(1).insert_at_back({ name = "nutrients", count = 1, spoil_percent = 0.999 })
    end
    if tick < 3000 then return false end
    local reject, klant = p.t.uit[2].kist, p.t.uit[1].kist
    H.meld(H.tel(reject, "spoilage") == 1 and H.tel(klant, "spoilage") == 0, "bederf",
      "reject=" .. H.tel(reject, "spoilage") .. " klant=" .. H.tel(klant, "spoilage") .. " ring=" .. H.op_ring(p.t))
    return true
  end,
}
