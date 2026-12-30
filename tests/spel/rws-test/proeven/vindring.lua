return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = 2 } } })
    for _, e in ipairs(t.ring) do H.sl("aanduiden", e, nil) end
    local n = H.sl("duid_ring", t.ring[20])
    H.meld(n == #t.ring, "vindring", tostring(n) .. " van " .. #t.ring)
    H.meld(H.sl("rol", t.uit[1].band) == nil, "vindring-afvoer-niet-mee", tostring(H.sl("rol", t.uit[1].band)))
    local los = H.lijn(20, 20, defines.direction.east, 4)
    H.meld(H.sl("duid_ring", los[1]) == 0, "vindring-open-band-geweigerd")
    -- aanduiden met een selectie, zoals de speler dat doet
    local ok = H.sl("wijs_toe", "klant", { t.uit[1].splitter, t.uit[1].kist })
    H.meld(ok == true, "wijstoe-uitgang", tostring(ok))
    local nee, reden = H.sl("wijs_toe", "klant", { t.uit[1].splitter })
    H.meld(nee == false and reden == "kist", "wijstoe-zonder-kist", tostring(reden))
  end,
  tik = function() return true end,
}
