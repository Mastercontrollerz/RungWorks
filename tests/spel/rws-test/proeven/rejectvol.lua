-- Een volle reject-kist mag de ring niet vastzetten.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = 2 }, { x = -8, rol = "reject" } } })
    p.t = t
    local r = t.uit[1].kist
    r.get_inventory(defines.inventory.chest).set_bar(2); r.insert({ name = "iron-plate", count = 100 })
    p.stock = H.bron(t, 0, "stock", { ["copper-plate"] = 300 })
  end,
  tik = function(H, p, tick)
    if tick < 120 then for i = 1, 2 do p.t.ring[40].get_transport_line(i).insert_at_back({ name = "iron-plate", count = 1 }) end end
    if tick == 8000 then H.sl("bestel", p.t.uit[2].kist, "copper-plate", 100) end
    if tick < 14000 then return false end
    local n = H.tel(p.t.uit[2].kist, "copper-plate")
    local codes = {}
    for _, s in ipairs(H.sl("status").storingen) do codes[s.code] = true end
    H.meld(n >= 100, "rejectvol-ring-blijft-rijden", tostring(n))
    H.meld(codes.reject_vol == true, "rejectvol-storing", serpent.line(codes))
    return true
  end,
}
