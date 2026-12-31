-- Het magazijn als ontvangstkist: splitter, band, aansluiting.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = {} })
    p.t = t
    -- splitter op x=-8 in de bovenkant van de ring, met een band omhoog tot aan het magazijn erboven
    for _, b in ipairs(t.ring) do
      if b.valid and b.position.y == t.y0 + 0.5 and b.position.x == -7.5 then b.destroy() end
    end
    local sp = H.bouw("express-splitter", -7.5, t.y0, defines.direction.east)
    H.sl("aanduiden", sp, "ring")
    for i = 1, 3 do H.bouw("express-transport-belt", -6.5, t.y0 + 0.5 - i, defines.direction.north) end
    p.m = H.bouw("rungworks-depot-magazijn", 0, t.y0 - 7, 0, { raise_built = true })
    H.dp("stel_poort", p.m, "b", 6, "in")
    H.sl("koppel_uitgang", sp, p.m, "klant")
    p.stock = H.bron(t, 0, "stock", { ["iron-plate"] = 200 })
    H.sl("regel", p.m, "iron-plate", 50, 100)
  end,
  tik = function(H, p, tick)
    if tick < 9000 then return false end
    local n = H.tel(p.m)
    H.meld(n >= 100 and n <= 104, "depot-als-ontvangstkist", n .. " stock=" .. H.tel(p.stock))
    return true
  end,
}
