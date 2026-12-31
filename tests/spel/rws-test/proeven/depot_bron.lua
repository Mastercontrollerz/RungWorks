-- Het magazijn is aanleverkist op de ring en krijgt zelf een regel: het mag zichzelf niet bevoorraden.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = -2 } } })
    p.t = t
    -- Magazijn onder de ring: aansluiting b vrij, de grijparm neemt uit de bovenzijde.
    p.m = H.bouw("rungworks-depot-magazijn", 0, t.y1 + 6, 0, { raise_built = true })
    p.arm = H.bouw("fast-inserter", 0.5, t.y1 + 1.5, defines.direction.south)
    p.m.insert({ name = "iron-plate", count = 300 })
    H.sl("meld_aanbod", p.m, p.arm)
    H.sl("bestel", t.uit[1].kist, "iron-plate", 40)
    H.sl("bestel", p.m, "iron-plate", 40)
  end,
  tik = function(H, p, tick)
    if tick < 9000 then return false end
    local klant = H.tel(p.t.uit[1].kist)
    H.meld(klant == 40, "depot-levert-aan-de-ring", tostring(klant))
    H.meld(H.tel(p.m) == 260 and H.op_ring(p.t) == 0, "depot-bevoorraadt-zichzelf-niet", H.tel(p.m) .. " ring=" .. H.op_ring(p.t))
    return true
  end,
}
