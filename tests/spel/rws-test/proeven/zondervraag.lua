local function leg(t, n)
  local lijn = t.ring[1].get_transport_line(1)
  lijn.insert_at_back({ name = "copper-plate", count = 1 })
end
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8, rol = "retour" }, { x = 2, rol = "reject" } } })
    p.t, p.n = t, 0
  end,
  tik = function(H, p, tick)
    local retour, reject = p.t.uit[1].kist, p.t.uit[2].kist
    if tick % 30 == 0 and p.n < 20 then leg(p.t); p.n = p.n + 1 end
    if tick == 600 then p.vroeg = H.tel(retour, "copper-plate") end
    if tick == 6000 then
      p.retour = H.tel(retour, "copper-plate")
      retour.get_inventory(defines.inventory.chest).set_bar(1) -- retour vol
      p.n = 0
    end
    if tick < 12000 then return false end
    H.meld(p.vroeg == 0, "zondervraag-eerst-rondes", "na 600 ticks in retour=" .. p.vroeg)
    H.meld(p.retour == 20, "zondervraag-retour", tostring(p.retour))
    H.meld(H.tel(reject, "copper-plate") == 20, "zondervraag-reject", tostring(H.tel(reject, "copper-plate")))
    return true
  end,
}
