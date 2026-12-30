return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 } } })
    p.t = t
    H.bron(t, 0, "stock", { ["iron-plate"] = 800 })
    H.sl("regel", t.uit[1].kist, "iron-plate", 50, 120)
  end,
  tik = function(H, p, tick)
    local kist = p.t.uit[1].kist
    if tick == 6000 then
      p.eerst = H.tel(kist)
      kist.remove_item({ name = "iron-plate", count = 90 })
    end
    if tick < 11000 then return false end
    local n = H.tel(kist)
    H.meld(p.eerst >= 120 and p.eerst <= 123 and n >= 120 and n <= 123, "minmax", p.eerst .. " daarna " .. n)
    return true
  end,
}
