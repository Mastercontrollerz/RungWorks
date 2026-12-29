-- RungWorks proef: wegwerpcode. Doel: antwoord op de vijf proefvragen uit het ontwerp.

local BANDEN = { "transport-belt", "underground-belt", "splitter", "lane-splitter", "linked-belt", "loader", "loader-1x1" }
local IS_BAND = {}
for _, t in ipairs(BANDEN) do IS_BAND[t] = true end
local LOG = "rungworks-proef.txt"

local function meld(tekst)
  local regel = "[" .. game.tick .. "] " .. tekst
  game.print("[RW] " .. tekst)
  helpers.write_file(LOG, regel .. "\n", true)
end

-- Voert f uit; een fout wordt gemeld in plaats van het spel te stoppen.
local function probeer(wat, f)
  local ok, uit = pcall(f)
  if not ok then meld("FOUT bij " .. wat .. ": " .. tostring(uit)) end
  return ok, uit
end

local function afstand(a, b)
  local dx, dy = a.x - b.x, a.y - b.y
  return math.sqrt(dx * dx + dy * dy)
end

local function plek(e)
  return e.name .. " (" .. math.floor(e.position.x) .. ", " .. math.floor(e.position.y) .. ")"
end

-- Alle stapels op alle lijnen van een bandtoestel.
local function stapels(e)
  local lijst = {}
  if not (e and e.valid and IS_BAND[e.type]) then return lijst end
  for i = 1, e.get_max_transport_line_index() do
    local lijn = e.get_transport_line(i)
    for _, d in ipairs(lijn.get_detailed_contents()) do
      lijst[#lijst + 1] = {
        id = d.unique_id, naam = d.stack.name, aantal = d.stack.count,
        lijn = i, toestel = e, pos = lijn.get_line_item_position(d.position),
      }
    end
  end
  return lijst
end

-- Bandtoestellen rond een punt, plus de andere kant van een ondergrondse band.
local function in_de_buurt(surface, pos, vorige)
  local lijst = surface.find_entities_filtered({ position = pos, radius = 12, type = BANDEN })
  if vorige and vorige.valid and vorige.type == "underground-belt" then
    local ok, ander = pcall(function() return vorige.neighbours end)
    if ok and ander then lijst[#lijst + 1] = ander end
  end
  return lijst
end

local function teken(surface, pos, tekst)
  rendering.draw_circle({ color = { r = 0, g = 1, b = 0 }, radius = 0.25, width = 3, target = pos, surface = surface, time_to_live = 2 })
  rendering.draw_text({ text = tekst, color = { r = 0, g = 1, b = 0 }, target = { pos.x + 0.3, pos.y - 0.6 }, surface = surface, time_to_live = 2 })
end

local function draadstatus(e)
  local uit = {}
  for naam, id in pairs({ groen = defines.wire_connector_id.circuit_green, rood = defines.wire_connector_id.circuit_red }) do
    local c = e.get_wire_connector(id, false)
    uit[#uit + 1] = naam .. "=" .. ((c and c.connection_count > 0) and "ja" or "nee")
  end
  table.sort(uit)
  return table.concat(uit, " ")
end

---------------------------------------------------------------- toetsen

local actie = {}

function actie.info(e)
  meld("Toestel: " .. plek(e) .. " type " .. e.type)
  probeer("draad lezen", function() meld("Draad: " .. draadstatus(e)) end)
  if IS_BAND[e.type] then
    probeer("band lezen", function()
      local lijst = stapels(e)
      meld(#lijst .. " stapels op " .. e.get_max_transport_line_index() .. " lijnen")
      for i = 1, math.min(#lijst, 6) do
        local s = lijst[i]
        meld("  #" .. s.id .. " " .. s.aantal .. "x " .. s.naam .. " lijn " .. s.lijn)
      end
    end)
  elseif e.type == "inserter" then
    probeer("grijparm lezen", function()
      local hand = e.held_stack
      meld("Hand: " .. (hand.valid_for_read and (hand.count .. "x " .. hand.name) or "leeg"))
    end)
  end
end

function actie.script(e)
  probeer("aan/uit via script op " .. e.type, function()
    e.disabled_by_script = not e.disabled_by_script
    meld("Via script: " .. plek(e) .. " staat nu " .. (e.disabled_by_script and "UIT" or "AAN") .. ". Kijk of dat in het spel klopt.")
  end)
end

function actie.draad(e)
  probeer("aan/uit via draad op " .. e.type, function()
    storage.draad = storage.draad or {}
    local uit = not storage.draad[e.unit_number]
    storage.draad[e.unit_number] = uit
    local cb = e.get_or_create_control_behavior()
    local signaal = { type = "virtual", name = "signal-A" }
    -- signal-A staat niet op de draad, dus 0: "> 0" is uit, "= 0" is aan.
    local voorwaarde = { first_signal = signaal, comparator = uit and ">" or "=", constant = 0 }
    if e.type == "splitter" then
      cb.set_output_side = uit
      cb.output_left_condition = voorwaarde
      meld("Splitter via draad: uitvoerkant " .. (uit and "aangestuurd" or "losgelaten") .. ". Noteer wat de splitter doet.")
    else
      cb.circuit_enable_disable = true
      cb.circuit_condition = voorwaarde
      meld("Via draad: " .. plek(e) .. " hoort nu " .. (uit and "UIT" or "AAN") .. " te staan.")
    end
    meld("Draad: " .. draadstatus(e))
  end)
end

function actie.volg(e)
  probeer("volgen starten", function()
    local lijst = stapels(e)
    if #lijst == 0 then return meld("Geen stapel op dit stuk. Zet de muis op een band met items.") end
    local s = lijst[1]
    storage.doel = { id = s.id, naam = s.naam, pos = s.pos, toestel = e, surface = e.surface, fase = "band" }
    meld("Volg #" .. s.id .. " " .. s.naam .. " op " .. plek(e))
  end)
end

function actie.splitter(e)
  if e.type ~= "splitter" then return meld("Zet de muis op een splitter.") end
  probeer("splitter instellen", function()
    local oud = storage.splitter
    if oud and oud.e == e and oud.kant == "right" then
      e.splitter_output_priority = "none"
      storage.splitter = nil
      return meld("Splitter vrijgegeven.")
    end
    local kant = (oud and oud.e == e) and "right" or "left"
    storage.splitter = { e = e, kant = kant, open = false }
    e.splitter_output_priority = kant == "left" and "right" or "left"
    meld("Splitter: de gevolgde stapel moet naar " .. (kant == "left" and "LINKS" or "RECHTS") .. ", de rest de andere kant.")
  end)
end

function actie.arm(e)
  if e.type ~= "inserter" then return meld("Zet de muis op een grijparm.") end
  probeer("arm instellen", function()
    if storage.arm and storage.arm.valid and storage.arm == e then
      e.disabled_by_script = false
      storage.arm = nil
      return meld("Arm vrijgegeven.")
    end
    storage.arm = e
    meld("Arm ingesteld: " .. plek(e) .. " mag alleen de gevolgde stapel pakken.")
  end)
end

function actie.meet(_, speler)
  probeer("meten", function()
    local banden = speler.surface.find_entities_filtered({ position = speler.position, radius = 100, type = BANDEN })
    local aantal = 0
    for _, b in ipairs(banden) do aantal = aantal + #stapels(b) end
    local klok = helpers.create_profiler()
    for _ = 1, 10 do
      for _, b in ipairs(banden) do stapels(b) end
    end
    klok.stop()
    klok.divide(10)
    meld(#banden .. " bandstukken, " .. aantal .. " stapels binnen 100 tegels. Tijd voor 1 keer alles lezen:")
    game.print({ "", "[RW] ", klok })
    helpers.write_file(LOG, { "", "  ", klok, "\n" }, true)
  end)
end

function actie.stop()
  if storage.arm and storage.arm.valid then storage.arm.disabled_by_script = false end
  if storage.splitter and storage.splitter.e.valid then storage.splitter.e.splitter_output_priority = "none" end
  storage.doel, storage.arm, storage.splitter = nil, nil, nil
  meld("Alles gestopt.")
end

for naam, f in pairs(actie) do
  script.on_event("rwp-" .. naam, function(event)
    local speler = game.get_player(event.player_index)
    local e = speler.selected
    if not e and naam ~= "meet" and naam ~= "stop" then
      return meld("Zet eerst de muis op een toestel.")
    end
    f(e, speler)
  end)
end

---------------------------------------------------------------- elke tick

local function kwijt(doel, reden)
  meld("KWIJT #" .. doel.id .. " " .. doel.naam .. ": " .. reden)
  storage.doel = nil
end

local function volg_band(doel)
  local zelfde_soort, gevonden = nil, nil
  for _, e in ipairs(in_de_buurt(doel.surface, doel.pos, doel.toestel)) do
    for _, s in ipairs(stapels(e)) do
      if s.id == doel.id then
        gevonden = s
      elseif s.naam == doel.naam and afstand(s.pos, doel.pos) < 0.2 then
        zelfde_soort = s
      end
    end
  end
  if gevonden then
    if gevonden.toestel ~= doel.toestel then
      meld("#" .. doel.id .. " nu op " .. plek(gevonden.toestel) .. " lijn " .. gevonden.lijn .. " (zelfde nummer)")
    end
    doel.toestel, doel.pos = gevonden.toestel, gevonden.pos
    return
  end
  -- Zit hij in de hand van een grijparm?
  for _, arm in ipairs(doel.surface.find_entities_filtered({ position = doel.pos, radius = 3, type = "inserter" })) do
    local hand = arm.held_stack
    if hand.valid_for_read and hand.name == doel.naam and afstand(arm.pickup_position, doel.pos) < 1 then
      meld("#" .. doel.id .. " opgepakt door " .. plek(arm) .. " (" .. hand.count .. " stuks in de hand)")
      doel.fase, doel.drager, doel.gezien = "hand", arm, nil
      return
    end
  end
  if zelfde_soort then
    meld("NUMMER VERANDERD: #" .. doel.id .. " werd #" .. zelfde_soort.id .. " op " .. plek(zelfde_soort.toestel))
    doel.id, doel.toestel, doel.pos = zelfde_soort.id, zelfde_soort.toestel, zelfde_soort.pos
    return
  end
  kwijt(doel, "niet meer gevonden bij " .. math.floor(doel.pos.x) .. ", " .. math.floor(doel.pos.y))
end

local function volg_hand(doel)
  local arm = doel.drager
  if not arm.valid then return kwijt(doel, "grijparm weg") end
  local bij_afleveren = arm.surface.find_entities_filtered({ position = arm.drop_position, radius = 0.6, type = BANDEN })
  local nu, beste = {}, nil
  for _, e in ipairs(bij_afleveren) do
    for _, s in ipairs(stapels(e)) do
      nu[s.id] = true
      if s.naam == doel.naam and doel.gezien and not doel.gezien[s.id]
        and (not beste or afstand(s.pos, arm.drop_position) < afstand(beste.pos, arm.drop_position)) then
        beste = s
      end
    end
  end
  teken(arm.surface, arm.held_stack_position, "in de hand")
  if beste and afstand(beste.pos, arm.drop_position) < 1 then
    meld("Neergelegd op " .. plek(beste.toestel) .. ": #" .. doel.id .. " is nu #" .. beste.id)
    doel.id, doel.toestel, doel.pos, doel.fase = beste.id, beste.toestel, beste.pos, "band"
    return
  end
  doel.gezien = nu
  if not arm.held_stack.valid_for_read then
    kwijt(doel, "neergelegd, maar niet op een band (kist of machine)")
  end
end

local function bedien_splitter(doel)
  local sp = storage.splitter
  if not sp or not sp.e.valid then return end
  local dichtbij = doel and doel.fase == "band" and doel.surface == sp.e.surface and afstand(doel.pos, sp.e.position) < 1.6
  if dichtbij and not sp.open then
    sp.open = true
    sp.e.splitter_output_priority = sp.kant
    meld("Splitter schakelt voor #" .. doel.id)
  elseif sp.open and not dichtbij then
    sp.open = false
    sp.e.splitter_output_priority = sp.kant == "left" and "right" or "left"
    if doel and doel.fase == "band" then
      -- Welke kant ging hij op, gezien in de rijrichting van de splitter?
      local r = sp.e.direction
      local v = r == defines.direction.north and { 0, -1 } or r == defines.direction.east and { 1, 0 }
        or r == defines.direction.south and { 0, 1 } or { -1, 0 }
      local links = (doel.pos.x - sp.e.position.x) * v[2] - (doel.pos.y - sp.e.position.y) * v[1]
      meld("Splitter: stapel ging naar " .. (links > 0 and "LINKS" or "RECHTS") .. ", gewenst " .. (sp.kant == "left" and "LINKS" or "RECHTS"))
    end
  end
end

local function bedien_arm(doel)
  local arm = storage.arm
  if not arm or not arm.valid then return end
  local hand_vol = arm.held_stack.valid_for_read
  local klaar = doel and doel.fase == "band" and doel.surface == arm.surface and afstand(doel.pos, arm.pickup_position) < 0.6
  if hand_vol or klaar then
    arm.disabled_by_script = false
    if hand_vol and doel and doel.fase == "band" and afstand(doel.pos, arm.pickup_position) < 1 then
      -- Heeft hij de juiste, of de buur?
      local nog_op_band = false
      for _, e in ipairs(in_de_buurt(arm.surface, doel.pos, doel.toestel)) do
        for _, s in ipairs(stapels(e)) do
          if s.id == doel.id then nog_op_band = true end
        end
      end
      if nog_op_band and not doel.buur_gemeld then
        doel.buur_gemeld = true
        meld("Arm pakte een ANDERE stapel dan #" .. doel.id .. " (" .. arm.held_stack.name .. ")")
      end
    end
  elseif afstand(arm.held_stack_position, arm.pickup_position) < 0.3 then
    -- Lege hand boven de pakplaats: wachten.
    arm.disabled_by_script = true
  else
    arm.disabled_by_script = false
  end
end

script.on_event(defines.events.on_tick, function()
  local doel = storage.doel
  if not (doel or storage.arm or storage.splitter) then return end
  local ok = probeer("volgen", function()
    if doel then
      if doel.fase == "hand" then volg_hand(doel) else volg_band(doel) end
    end
    doel = storage.doel
    bedien_splitter(doel)
    bedien_arm(doel)
    if doel and doel.fase == "band" then teken(doel.surface, doel.pos, "#" .. doel.id) end
  end)
  -- Na een fout stoppen, anders komt dezelfde melding 60 keer per seconde.
  if not ok then storage.doel, storage.arm, storage.splitter = nil, nil, nil end
end)
