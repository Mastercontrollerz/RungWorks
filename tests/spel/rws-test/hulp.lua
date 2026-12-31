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

local east, west, north, south = defines.direction.east, defines.direction.west, defines.direction.north, defines.direction.south
local BAND, UIT, ARM = "express-transport-belt", "express-splitter", "fast-inserter"
local function sl(f, ...) return remote.call("rungworks-sortline", f, ...) end
H.sl = sl

function H.stroom()
  H.bouw("electric-energy-interface", -40, -20, north)
  for x = -36, 40, 16 do
    for _, y in ipairs({ -18, -2, 14 }) do H.bouw("substation", x, y, north) end
  end
end

-- Proefsorter: ring van 24 x 8 tegels met linksboven tegel (-12, -4), rijrichting met de klok mee.
-- `uitgangen` = { {x=..., rol="klant"|"retour"|"reject"}, ... } langs de bovenkant.
function H.sorter(opties)
  H.vlak(); H.stroom()
  local x0, y0, x1, y1 = -12, -4, 11, 3
  local t = { ring = {}, uit = {}, x0 = x0, y0 = y0, x1 = x1, y1 = y1 }
  local splitters = {}
  local heeft_reject = false
  for _, u in ipairs(opties.uitgangen or {}) do
    splitters[u.x] = u
    if u.rol == "reject" then heeft_reject = true end
  end
  if not heeft_reject and not opties.zonder_reject then splitters[8] = { x = 8, rol = "reject" } end
  local function band(x, y, r)
    local e = H.bouw(BAND, x + 0.5, y + 0.5, r); t.ring[#t.ring + 1] = e; return e
  end
  for x = x0, x1 - 1 do
    local u = splitters[x]
    if u then
      u.splitter = H.bouw(UIT, x + 0.5, y0, east); t.ring[#t.ring + 1] = u.splitter
      u.band = H.bouw(BAND, x + 1.5, y0 - 0.5, north)
      H.bouw(BAND, x + 1.5, y0 - 1.5, north)
      u.arm = H.bouw(ARM, x + 1.5, y0 - 2.5, south)
      u.kist = H.bouw("steel-chest", x + 1.5, y0 - 3.5, north)
      if u.rol == "reject" and not heeft_reject then t.reject = u else t.uit[#t.uit + 1] = u end
    else
      -- de tegel na een splitter hoort gewoon bij de ring
      band(x, y0, east)
    end
  end
  for y = y0, y1 - 1 do band(x1, y, south) end
  for x = x1, x0 + 1, -1 do band(x, y1, west) end
  for y = y1, y0 + 1, -1 do band(x0, y, north) end
  for _, e in ipairs(t.ring) do sl("aanduiden", e, "ring") end
  if t.reject then sl("koppel_uitgang", t.reject.splitter, t.reject.kist, "reject") end
  for _, u in ipairs(t.uit) do sl("koppel_uitgang", u.splitter, u.kist, u.rol or "klant") end
  return t
end

-- Kist met arm onder de ring, op tegel x. `rol` = "stock" of "reject".
function H.bron(t, x, rol, inhoud)
  local kist = H.bouw("steel-chest", x + 0.5, t.y1 + 2.5, north)
  local arm = H.bouw(ARM, x + 0.5, t.y1 + 1.5, south)
  for item, n in pairs(inhoud or {}) do kist.insert({ name = item, count = n }) end
  sl("bron", kist, arm, rol or "stock")
  return kist, arm
end

function H.tel(e, item) return e.get_item_count(item or "iron-plate") end

-- Alles wat los op de ring ligt, per item.
function H.op_ring(t, item)
  local gezien, n = {}, 0
  for _, e in ipairs(t.ring) do if e.valid then
    for i = 1, e.get_max_transport_line_index() do
      for _, d in ipairs(e.get_transport_line(i).get_detailed_contents()) do
        if not gezien[d.unique_id] and (not item or d.stack.name == item) then
          gezien[d.unique_id] = true; n = n + d.stack.count
        end
      end
    end
  end end
  return n
end

local function dp(f, ...) return remote.call("rungworks-depot", f, ...) end
H.dp = dp

-- Magazijn op (0,0). Geeft de entiteit; `staand` draait het een kwartslag.
function H.depot(staand)
  H.vlak(); H.stroom()
  return H.bouw("rungworks-depot-magazijn" .. (staand and "-staand" or ""), 0, 0, north, { raise_built = true })
end

-- Band van `n` tegels net buiten aansluiting `zijde`..`nr`; in = naar het gebouw toe.
function H.poortband(zijde, nr, richting, n, staand)
  local lang = -12.5 + nr
  local teken = zijde == "a" and -1 or 1
  local uit_richting = staand and (teken < 0 and west or east) or (teken < 0 and north or south)
  local terug = { [north] = south, [south] = north, [east] = west, [west] = east }
  local lijst = {}
  for i = 1, n or 2 do
    local af = teken * (3.5 + i)
    local x, y = lang, af
    if staand then x, y = af, lang end
    lijst[i] = H.bouw(BAND, x, y, richting == "in" and terug[uit_richting] or uit_richting)
  end
  return lijst
end

function H.voer(banden, item)
  local b = banden[#banden]
  for i = 1, 2 do b.get_transport_line(i).insert_at_back({ name = item, count = 1 }) end
end

function H.op_banden(lijsten, item)
  local t = { ring = {} }
  for _, l in ipairs(lijsten) do for _, b in ipairs(l) do t.ring[#t.ring + 1] = b end end
  return H.op_ring(t, item)
end

function H.poorten(m)
  return m.surface.count_entities_filtered({ name = "rungworks-depot-poort" })
end

return H
