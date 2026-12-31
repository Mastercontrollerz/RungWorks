return {
  luister = "rungworks-depot-tekort",
  opzet = function(H, p)
    p.m = H.depot()
    p.band = H.poortband("a", 2, "in", 3)
    H.dp("grens", p.m, "iron-plate", 10, 100)
    H.dp("grens", p.m, "wood", 50, 80)
    H.dp("stel_poort", p.m, "a", 2, "in_product", "iron-plate")
    p.meldingen = {}
  end,
  gebeurtenis = function(p, e) p.meldingen[e.item] = (p.meldingen[e.item] or 0) + 1 end,
  tik = function(H, p, tick)
    if tick < 900 then H.voer(p.band, "iron-plate") end
    if tick < 1200 then return false end
    local n = H.tel(p.m, "iron-plate")
    H.meld(n >= 100 and n <= 112, "depot-stopt-op-maximum", tostring(n))
    H.meld(p.meldingen.wood == 1 and p.meldingen["iron-plate"] == 1, "depot-tekort-een-keer", serpent.line(p.meldingen))
    return true
  end,
}
