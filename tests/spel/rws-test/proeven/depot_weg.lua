return {
  opzet = function(H, p)
    p.m = H.depot()
    p.m.insert({ name = "iron-plate", count = 100 })
    for i = 1, 5 do H.dp("stel_poort", p.m, "a", i, "in") end
  end,
  tik = function(H, p, tick)
    if tick == 60 then p.voor = H.poorten(p.m); p.m.destroy({ raise_destroy = true }) end
    if tick < 120 then return false end
    local s = game.surfaces[1]
    local n = s.count_entities_filtered({ name = "rungworks-depot-poort" })
    H.meld(p.voor == 5 and n == 0, "depot-weg-ruimt-aansluitingen-op", p.voor .. " -> " .. n)
    return true
  end,
}
