-- Het menu van SortLine. Alles is klikbaar; elk tabblad begint met uitleg.
local sorter = require("core.sorter")
local ring = require("spel.ring")
local werk = require("spel.werk")
local storing = require("spel.storing")

local M = {}
local NAAM = "rws_menu"
M.TABS = { "bestellingen", "afvoeren", "aanduiden", "storingen", "instellingen", "uitleg" }
M.MODI = { "ring", "invoer", "klant", "retour", "reject", "stock", "reject_bron", "wis" }
M.GEREEDSCHAP = "rungworks-sortline-aanduider"

local function t(sleutel, ...) return { "rungworks-sortline." .. sleutel, ... } end

local function ui(speler)
  storage.gui = storage.gui or {}
  storage.gui[speler.index] = storage.gui[speler.index] or { tab = "bestellingen" }
  return storage.gui[speler.index]
end

local function knop(ouder, actie, caption, tags, stijl)
  tags = tags or {}; tags.rws = actie
  return ouder.add({ type = "button", caption = caption, tags = tags, style = stijl })
end

local function tekst(ouder, caption, breed)
  local l = ouder.add({ type = "label", caption = caption })
  if breed then l.style.single_line = false; l.style.maximal_width = 640 end
  return l
end

local function uitgang_van(naam)
  for n, u in pairs(storage.uitgangen) do
    if u.naam == naam and u.kist.valid then return n, u end
  end
end

local function plek(e) return math.floor(e.position.x) .. ", " .. math.floor(e.position.y) end

local function status_van(o)
  if o.onderweg > 0 then return t("status_onderweg", o.onderweg) end
  for _, b in pairs(storage.bronnen) do
    if b.kist.valid and b.kist.get_inventory(defines.inventory.chest).get_item_count(o.item) > 0 then
      return t("status_wacht")
    end
  end
  return t("status_geen_aanbod")
end

local tab = {}

function tab.bestellingen(f)
  if #storage.s.orders == 0 then return tekst(f, t("geen_bestellingen")) end
  local tabel = f.add({ type = "table", column_count = 5 })
  for _, k in ipairs({ "wat", "aantal", "naar", "status" }) do tekst(tabel, t("kolom_" .. k)) end
  tekst(tabel, "")
  for _, o in ipairs(storage.s.orders) do
    local _, u = uitgang_van(o.doel)
    tekst(tabel, "[item=" .. o.item .. ",quality=" .. (o.kwaliteit or "normal") .. "]")
    tekst(tabel, o.geleverd .. " / " .. o.aantal)
    tekst(tabel, u and plek(u.kist) or "-")
    tekst(tabel, status_van(o))
    knop(tabel, "toon", t("toon"), { order = o.id })
  end
end

function tab.afvoeren(f)
  local aantal = 0
  for n, u in pairs(storage.uitgangen) do
    if u.kist.valid and u.splitter.valid then
      aantal = aantal + 1
      local vak = f.add({ type = "frame", direction = "vertical", style = "inside_shallow_frame_with_padding" })
      local kop = vak.add({ type = "flow", direction = "horizontal" })
      tekst(kop, t("uitgang_" .. u.rol, plek(u.kist)))
      knop(kop, "toon", t("toon"), { uitgang = n })
      if u.rol == "klant" then
        for _, r in pairs(storage.s.regels) do
          if r.naam == u.naam then
            local rij = vak.add({ type = "flow", direction = "horizontal" })
            tekst(rij, "[item=" .. r.item .. ",quality=" .. r.kwaliteit .. "]")
            tekst(rij, t("regel", r.min, r.max))
            knop(rij, "wis_regel", t("wissen"), { naam = u.naam, item = r.item, kwaliteit = r.kwaliteit })
          end
        end
        local nieuw = vak.add({ type = "flow", direction = "horizontal", name = "nieuw" })
        nieuw.add({ type = "choose-elem-button", name = "item", elem_type = "item-with-quality" })
        tekst(nieuw, t("minimum"))
        nieuw.add({ type = "textfield", name = "min", numeric = true, text = "50" }).style.width = 70
        tekst(nieuw, t("maximum"))
        nieuw.add({ type = "textfield", name = "max", numeric = true, text = "100" }).style.width = 70
        knop(nieuw, "bewaar_regel", t("bewaren"), { uitgang = n })
      end
    end
  end
  if aantal == 0 then tekst(f, t("geen_uitgangen"), true) end
end

function tab.aanduiden(f)
  for _, modus in ipairs(M.MODI) do
    local rij = f.add({ type = "flow", direction = "horizontal" })
    knop(rij, "modus", t("modus_" .. modus), { modus = modus }).style.width = 180
    tekst(rij, t("hulp_" .. modus), true)
  end
end

function tab.storingen(f)
  local lijst = storing.lijst()
  if #lijst == 0 then return tekst(f, t("geen_storingen")) end
  knop(f, "wis_storingen", t("alles_wissen"))
  for i, s in ipairs(lijst) do
    local rij = f.add({ type = "flow", direction = "horizontal" })
    tekst(rij, t("storing_" .. s.code), true)
    if s.plek then knop(rij, "toon", t("toon"), { storing = i }) end
  end
end

function tab.instellingen(f)
  local tabel = f.add({ type = "table", column_count = 3, name = "velden" })
  tekst(tabel, t("rondes"))
  tabel.add({ type = "textfield", name = "rondes", numeric = true, text = tostring(storage.s.maxRondes) })
  tekst(tabel, t("hulp_rondes"), true)
  tekst(tabel, t("vulgrens"))
  tabel.add({ type = "textfield", name = "vulgrens", numeric = true, text = tostring(math.floor(storage.vulgrens * 100 + 0.5)) })
  tekst(tabel, t("hulp_vulgrens"), true)
  tekst(tabel, t("stroom"))
  tabel.add({ type = "checkbox", name = "stroom", state = storage.stroom == true })
  tekst(tabel, t("hulp_stroom"), true)
  tekst(tabel, t("eco"))
  tabel.add({ type = "checkbox", name = "eco", state = storage.eco ~= false })
  tekst(tabel, t("hulp_eco"), true)
  knop(f, "bewaar_instellingen", t("bewaren"))
end

function tab.uitleg(f)
  for i = 1, 6 do tekst(f, t("stap_" .. i), true) end
end

function M.sluit(speler)
  local v = speler.gui.screen[NAAM]
  if v then v.destroy() end
end

function M.open(speler, welk)
  local u = ui(speler)
  u.tab = welk or u.tab
  M.sluit(speler)
  local v = speler.gui.screen.add({ type = "frame", name = NAAM, direction = "vertical", caption = t("titel") })
  v.auto_center = true
  local tabs = v.add({ type = "flow", direction = "horizontal" })
  for _, naam in ipairs(M.TABS) do
    knop(tabs, "tab", t("tab_" .. naam), { tab = naam }).enabled = naam ~= u.tab
  end
  knop(tabs, "sluit", t("sluiten"))
  tekst(v, t("uitleg_" .. u.tab), true)
  local inhoud = v.add({ type = "scroll-pane", name = "inhoud" })
  inhoud.style.maximal_height = 500
  inhoud.style.minimal_width = 660
  tab[u.tab](inhoud)
  speler.opened = v
end

-- Alleen de lijsten die vanzelf veranderen worden ververst, zodat getypte waarden blijven staan.
function M.ververs(speler)
  local u = ui(speler)
  local v = speler.gui.screen[NAAM]
  if v and (u.tab == "bestellingen" or u.tab == "storingen") then
    v.inhoud.clear()
    tab[u.tab](v.inhoud)
  end
end

-- Licht de weg van elke bron naar de uitgang op.
local function toon_route(speler, u)
  for _, b in pairs(storage.bronnen) do
    if b.arm.valid then
      local start = b.arm.surface.find_entities_filtered({ position = b.arm.drop_position, type = { "transport-belt", "underground-belt", "splitter" } })[1]
      local e = start
      for _ = 1, 2000 do
        if not e or ring.rol(e) ~= "ring" then break end
        rendering.draw_circle({ color = { r = 0.2, g = 0.9, b = 0.2 }, radius = 0.2, filled = true,
          target = e, surface = e.surface, players = { speler }, time_to_live = 600 })
        if e == u.splitter then break end
        e = ring.volgende(e)
        if e == start then break end
      end
    end
  end
end

local function toon(speler, tags)
  local entity
  if tags.order then
    local o = sorter.order(storage.s, tags.order)
    local _, u = uitgang_van(o and o.doel)
    if u then entity = u.kist; toon_route(speler, u) end
  elseif tags.uitgang then
    local u = storage.uitgangen[tags.uitgang]
    entity = u and u.kist
  elseif tags.storing then
    local s = storing.lijst()[tags.storing]
    if s and s.plek then
      speler.set_controller({ type = defines.controllers.remote, position = { s.plek.x, s.plek.y }, surface = s.plek.vlak })
    end
  end
  if entity and entity.valid then speler.centered_on = entity end
  M.sluit(speler)
end

function M.klik(speler, element)
  local tags, actie = element.tags, element.tags.rws
  if actie == "tab" then return M.open(speler, tags.tab)
  elseif actie == "sluit" then return M.sluit(speler)
  elseif actie == "toon" then return toon(speler, tags)
  elseif actie == "modus" then
    ui(speler).modus = tags.modus
    if speler.clear_cursor() then
      speler.cursor_stack.set_stack({ name = M.GEREEDSCHAP })
      speler.print(t("kies_nu", t("modus_" .. tags.modus)))
    end
    return M.sluit(speler)
  elseif actie == "bewaar_regel" then
    local rij = element.parent
    local keuze = rij.item.elem_value
    local u = storage.uitgangen[tags.uitgang]
    if not (keuze and u and u.kist.valid) then return speler.print(t("kies_item")) end
    local ok, reden = werk.regel(u.kist, keuze.name, tonumber(rij.min.text), tonumber(rij.max.text), keuze.quality)
    if not ok then return speler.print(t("reden_" .. reden)) end
  elseif actie == "wis_regel" then
    sorter.wis_regel(storage.s, tags.naam, tags.item, tags.kwaliteit)
  elseif actie == "wis_storingen" then
    storing.wis_alles()
  elseif actie == "bewaar_instellingen" then
    local velden = element.parent.velden
    local ok = werk.instelling("rondes", tonumber(velden.rondes.text) or 0)
    ok = werk.instelling("vulgrens", (tonumber(velden.vulgrens.text) or 0) / 100) and ok
    werk.instelling("stroom", velden.stroom.state and 1 or 0)
    werk.instelling("eco", velden.eco.state and 1 or 0)
    speler.print(t(ok and "bewaard" or "ongeldig"))
  end
  M.open(speler)
end

function M.modus(speler) return ui(speler).modus end

return M
