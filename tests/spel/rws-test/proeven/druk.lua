return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8, rol = "retour" }, { x = 2, rol = "reject" } } })
    p.t = t
    H.sl("instelling", "vulgrens", 0.95)
    H.sl("instelling", "rondes", 20)
  end,
  tik = function(H, p, tick)
    if tick < 600 then
      for i = 1, 2 do
        for k = 1, 60, 2 do
          local lijn = p.t.ring[k].get_transport_line(i)
          if lijn.can_insert_at_back() then lijn.insert_at_back({ name = "copper-plate", count = 1 }) end
        end
      end
    end
    if tick == 900 then H.meld(true, "druk", "stapels op de ring=" .. H.op_ring(p.t)) end
    return tick >= 900
  end,
}
