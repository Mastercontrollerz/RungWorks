-- Instellingen kopiëren vervangt die van het doel, ook van liggend naar staand.
return {
  opzet = function(H, p)
    p.a = H.depot()
    p.b = H.bouw("rungworks-depot-magazijn-staand", 30, 0, defines.direction.north, { raise_built = true })
    H.dp("stel_poort", p.a, "a", 3, "in"); H.dp("stel_poort", p.b, "b", 9, "in")
    H.dp("kopieer", p.a, p.b)
  end,
  tik = function(H, p, tick)
    if tick < 20 then return false end
    local s = H.dp("status", p.b)
    H.meld(s.poorten.a3 ~= nil and s.poorten.b9 == nil and H.poorten(p.a) == 2, "depot-plakken", tostring(H.poorten(p.a)))
    return true
  end,
}
