return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = {} })
    p.t = t
    p.voer = H.lijn(6, t.y1 + 4, defines.direction.north, 4, "express-transport-belt")
    H.sl("aanduiden", p.voer[2], "invoer")
  end,
  tik = function(H, p, tick)
    if tick == 100 then
      local pos = p.voer[2].position
      p.voer[2].destroy({ raise_destroy = true })
      p.voer[2] = H.bouw("express-transport-belt", pos.x, pos.y, defines.direction.north)
      H.sl("wijs_toe", "invoer", { p.voer[2] })
    end
    if tick == 200 then H.sl("instelling", "vulgrens", 0.1) end
    if tick > 200 then for i = 1, 2 do p.voer[1].get_transport_line(i).insert_at_back({ name = "iron-plate", count = 1 }) end end
    if tick < 3000 then return false end
    local grens = math.floor(H.sl("status").capaciteit * 0.1)
    H.meld(H.op_ring(p.t) <= grens + 24, "poort-na-herbouw", H.op_ring(p.t) .. " grens " .. grens)
    return true
  end,
}
