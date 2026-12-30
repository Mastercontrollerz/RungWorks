-- Marge boven de grens: wat op de ene tegel na de poort ligt komt nog aan.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t, p.max, p.n = t, 0, 0
    -- invoerlijn van onderen, met een poort
    local onder = H.lijn(6, t.y1 + 1, defines.direction.north, 1, "express-transport-belt")[1]
    p.poort = H.bouw("express-transport-belt", 6.5, t.y1 + 2.5, defines.direction.north)
    p.voer = H.bouw("express-transport-belt", 6.5, t.y1 + 3.5, defines.direction.north)
    H.sl("aanduiden", p.poort, "invoer")
    H.sl("instelling", "vulgrens", 0.2)
  end,
  tik = function(H, p, tick)
    for i = 1, 2 do p.voer.get_transport_line(i).insert_at_back({ name = "copper-plate", count = 1 }) end
    if tick % 300 == 0 then
      local n = H.op_ring(p.t)
      if n > p.max then p.max = n end
    end
    if tick < 9000 then return false end
    local s = H.sl("status")
    H.meld(p.max >= s.capaciteit * 0.2 - 8 and p.max <= s.capaciteit * 0.2 + 16, "overvol-vulgrens", "hoogste=" .. p.max .. " capaciteit=" .. s.capaciteit)
    return true
  end,
}
