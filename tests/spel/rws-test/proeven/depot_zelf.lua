-- Een magazijn dat tegelijk aanleveren en ontvangen is, mag niet uit zichzelf bijvullen.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = {} })
    p.t, p.max = t, 0
    for _, b in ipairs(t.ring) do
      if b.valid and b.position.y == t.y0 + 0.5 and b.position.x == -7.5 then b.destroy() end
    end
    local sp = H.bouw("express-splitter", -7.5, t.y0, defines.direction.east)
    H.sl("aanduiden", sp, "ring")
    H.bouw("express-transport-belt", -6.5, t.y0 - 0.5, defines.direction.north)
    p.m = H.bouw("rungworks-depot-magazijn", 0, t.y0 - 5, 0, { raise_built = true })
    H.dp("stel_poort", p.m, "b", 6, "in")
    H.sl("koppel_uitgang", sp, p.m, "klant")
    local arm = H.bouw("fast-inserter", 0.5, t.y0 - 0.5, defines.direction.north)
    p.m.insert({ name = "iron-plate", count = 30 })
    H.sl("meld_aanbod", p.m, arm)
    H.sl("regel", p.m, "iron-plate", 50, 100)
  end,
  tik = function(H, p, tick)
    if tick % 10 == 0 then p.max = math.max(p.max, H.op_ring(p.t)) end
    if tick < 3000 then return false end
    H.meld(p.max == 0 and H.tel(p.m) == 30, "depot-niet-uit-zichzelf", "op ring=" .. p.max .. " in magazijn=" .. H.tel(p.m))
    return true
  end,
}
