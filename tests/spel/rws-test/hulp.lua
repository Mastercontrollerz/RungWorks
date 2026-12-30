local H = {}

function H.vlak()
  local s = game.surfaces[1]
  s.request_to_generate_chunks({ 0, 0 }, 4)
  s.force_generate_chunk_requests()
  for _, e in pairs(s.find_entities({ { -90, -90 }, { 90, 90 } })) do
    if e.type ~= "character" then e.destroy() end
  end
  local tegels = {}
  for x = -60, 59 do
    for y = -40, 39 do tegels[#tegels + 1] = { name = "stone-path", position = { x, y } } end
  end
  s.set_tiles(tegels)
  return s
end

function H.bouw(naam, x, y, richting, extra)
  local d = { name = naam, position = { x, y }, direction = richting, force = "player" }
  for k, v in pairs(extra or {}) do d[k] = v end
  return assert(game.surfaces[1].create_entity(d), "bouwen mislukt: " .. naam .. " op " .. x .. "," .. y)
end

-- Een recht stuk band van n tegels, vanaf tegel (x, y).
function H.lijn(x, y, richting, n, naam)
  local v = ({ [defines.direction.east] = { 1, 0 }, [defines.direction.west] = { -1, 0 },
    [defines.direction.south] = { 0, 1 }, [defines.direction.north] = { 0, -1 } })[richting]
  local lijst = {}
  for i = 0, n - 1 do
    lijst[#lijst + 1] = H.bouw(naam or "transport-belt", x + v[1] * i + 0.5, y + v[2] * i + 0.5, richting)
  end
  return lijst
end

-- Haal alles van een bandstuk en tel het per itemsoort in `teller`.
function H.leeg(band, teller)
  for i = 1, 2 do
    local lijn = band.get_transport_line(i)
    for _, it in pairs(lijn.get_contents()) do teller[it.name] = (teller[it.name] or 0) + it.count end
    lijn.clear()
  end
end

function H.meld(ok, naam, reden)
  helpers.write_file("rws-test.txt", (ok and "OK " or "FOUT ") .. naam .. (reden and (": " .. reden) or "") .. "\n", true)
end

return H
