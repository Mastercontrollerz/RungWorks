-- Het venster van het magazijn. Alles is klikbaar; elk tabblad begint met uitleg.
local V = require("core.voorraad")
local depot = require("spel.depot")

local M = {}
local NAAM = "rwd_menu"
M.TABS = { "aansluitingen", "voorraad", "bestellingen", "uitleg" }
local KORT = { ["in"] = "IN", in_product = "IN*", uit_product = "UIT", bestelling = "B" }

local function t(sleutel, ...) return { "rungworks-depot." .. sleutel, ... } end

local function ui(speler)
  storage.gui = storage.gui or {}
  storage.gui[speler.index] = storage.gui[speler.index] or { tab = "aansluitingen", keuze = {} }
  return storage.gui[speler.index]
end

local function knop(ouder, actie, caption, tags, stijl)
  tags = tags or {}; tags.rwd = actie
  return ouder.add({ type = "button", caption = caption, tags = tags, style = stijl })
end

local function tekst(ouder, caption, breed)
  local l = ouder.add({ type = "label", caption = caption })
  if breed then l.style.single_line = false; l.style.maximal_width = 880 end
  return l
end

local function rij(ouder, naam) return ouder.add({ type = "flow", direction = "horizontal", name = naam }) end

local function icoon(item, kwaliteit) return "[item=" .. item .. ",quality=" .. (kwaliteit or "normal") .. "]" end

local function invoerveld(ouder, naam, waarde)
  local v = ouder.add({ type = "textfield", name = naam, numeric = true, text = waarde })
  v.style.width = 80
  return v
end

local function dep_van(speler)
  local dep = storage.depots[ui(speler).magazijn]
  if dep and dep.entity.valid then return dep end
end

local tab = {}

function tab.aansluitingen(f, speler, dep)
  local keuze = ui(speler).keuze
  for _, zijde in ipairs({ "a", "b" }) do
    local kop = rij(f)
    tekst(kop, t((dep.staand and "zijde_staand_" or "zijde_") .. zijde))
    knop(kop, "kies_zijde", t("hele_zijde"), { zijde = zijde })
    local r = rij(f)
    for nr = 1, V.PER_ZIJDE do
      local poort = zijde .. nr
      local p = dep.d.poorten[poort]
      local uitleg = p and t("modus_" .. p.modus) or t("modus_uit")
      local b = knop(r, "kies", p and KORT[p.modus] or tostring(nr), { poort = poort })
      b.tooltip = { "", nr, ": ", uitleg, p and p.item and (" " .. icoon(p.item, p.kwaliteit)) or "" }
      b.toggled = keuze[poort] == true
      b.style.width = 34
      b.style.padding = 0
    end
  end
  local kies = rij(f)
  knop(kies, "kies_niets", t("niets_kiezen"))
  local r = rij(f, "zetten")
  tekst(r, t("product"))
  r.add({ type = "choose-elem-button", name = "product", elem_type = "item-with-quality" })
  knop(r, "zet", t("modus_uit"), { modus = "uit" })
  for _, modus in ipairs(V.MODI) do knop(r, "zet", t("modus_" .. modus), { modus = modus }) end
end

local function voorraadlijst(lijst, speler, dep)
  local overzicht = V.overzicht(dep.d, depot.tel(dep))
  if #overzicht == 0 then return tekst(lijst, t("leeg")) end
  local tabel = lijst.add({ type = "table", column_count = 6 })
  for _, k in ipairs({ "wat", "aantal", "min", "max", "status" }) do tekst(tabel, t("kolom_" .. k)) end
  tekst(tabel, "")
  for _, r in ipairs(overzicht) do
    tekst(tabel, icoon(r.item, r.kwaliteit))
    tekst(tabel, tostring(r.aantal))
    tekst(tabel, r.min and tostring(r.min) or "-")
    tekst(tabel, r.max and tostring(r.max) or "-")
    tekst(tabel, r.status == "tekort" and t("status_tekort", r.tekort)
      or r.status == "boven" and t("status_boven", r.over) or t("status_ok"))
    if r.min then knop(tabel, "wis_grens", t("wissen"), { item = r.item, kwaliteit = r.kwaliteit })
    else tekst(tabel, "") end
  end
end

local function bestellijst(lijst, speler, dep)
  if #dep.d.orders == 0 then return tekst(lijst, t("geen_bestellingen")) end
  local tabel = lijst.add({ type = "table", column_count = 4 })
  for _, k in ipairs({ "wat", "geladen", "banden" }) do tekst(tabel, t("kolom_" .. k)) end
  tekst(tabel, "")
  for _, o in ipairs(dep.d.orders) do
    tekst(tabel, icoon(o.item, o.kwaliteit))
    tekst(tabel, (o.aantal - o.rest) .. " / " .. o.aantal)
    tekst(tabel, tostring(o.banden))
    knop(tabel, "annuleer", t("annuleren"), { order = o.id })
  end
end

local LIJSTEN = { voorraad = voorraadlijst, bestellingen = bestellijst }

function tab.voorraad(f, speler, dep)
  local r = rij(f, "nieuw")
  r.add({ type = "choose-elem-button", name = "item", elem_type = "item-with-quality" })
  tekst(r, t("kolom_min"))
  invoerveld(r, "min", "100")
  tekst(r, t("kolom_max"))
  invoerveld(r, "max", "400")
  knop(r, "bewaar_grens", t("bewaren"))
  voorraadlijst(f.add({ type = "scroll-pane", name = "lijst" }), speler, dep)
end

function tab.bestellingen(f, speler, dep)
  local r = rij(f, "nieuw")
  r.add({ type = "choose-elem-button", name = "item", elem_type = "item-with-quality" })
  tekst(r, t("kolom_aantal"))
  invoerveld(r, "aantal", "200")
  tekst(r, t("kolom_banden"))
  invoerveld(r, "banden", "6")
  knop(r, "bestel", t("bestellen"))
  bestellijst(f.add({ type = "scroll-pane", name = "lijst" }), speler, dep)
end

function tab.uitleg(f)
  for i = 1, 5 do tekst(f, t("stap_" .. i), true) end
end

function M.sluit(speler)
  local v = speler.gui.screen[NAAM]
  if v then v.destroy() end
end

function M.open(speler, welk)
  local u, dep = ui(speler), dep_van(speler)
  M.sluit(speler)
  if not dep then return end
  u.tab = welk or u.tab
  local v = speler.gui.screen.add({ type = "frame", name = NAAM, direction = "vertical", caption = t("titel") })
  v.auto_center = true
  local tabs = rij(v)
  for _, naam in ipairs(M.TABS) do
    knop(tabs, "tab", t("tab_" .. naam), { tab = naam }).enabled = naam ~= u.tab
  end
  knop(tabs, "open_kist", t("open_kist"))
  knop(tabs, "sluit", t("sluiten"))
  tekst(v, t("uitleg_" .. u.tab), true)
  local inhoud = v.add({ type = "flow", direction = "vertical", name = "inhoud" })
  inhoud.style.minimal_width = 880
  tab[u.tab](inhoud, speler, dep)
  speler.opened = v
end

-- De speler klikt een magazijn aan: ons venster in plaats van de kist.
function M.geopend(speler, entity)
  local dep = depot.van(entity)
  if not dep then return end
  local u = ui(speler)
  if u.gewoon then return end
  if u.magazijn ~= entity.unit_number then u.magazijn, u.keuze = entity.unit_number, {} end
  M.open(speler)
end

-- Alleen de lijsten die vanzelf veranderen, zodat getypte waarden blijven staan.
function M.ververs(speler)
  local u = ui(speler)
  local v = speler.gui.screen[NAAM]
  local dep = v and dep_van(speler)
  if v and not dep then return M.sluit(speler) end
  if v and LIJSTEN[u.tab] then
    local lijst = v.inhoud.lijst
    lijst.clear()
    LIJSTEN[u.tab](lijst, speler, dep)
  end
end

local function zet(speler, dep, element, modus)
  local keuze = ui(speler).keuze
  if not next(keuze) then return speler.print(t("reden_keuze")) end
  local product = element.parent.product.elem_value
  for poort in pairs(keuze) do
    local ok, reden = depot.stel_poort(dep.entity, poort, modus ~= "uit" and modus or nil,
      product and product.name, product and product.quality)
    if not ok then return speler.print(t("reden_" .. reden)) end
  end
  return true
end

function M.klik(speler, element)
  local tags, actie = element.tags, element.tags.rwd
  local u, dep = ui(speler), dep_van(speler)
  if actie == "sluit" or not dep then return M.sluit(speler) end
  if actie == "tab" then return M.open(speler, tags.tab)
  elseif actie == "open_kist" then
    M.sluit(speler)
    -- De vlag geldt alleen tijdens deze toewijzing; de volgende klik toont weer ons venster.
    u.gewoon = true
    speler.opened = dep.entity
    u.gewoon = nil
    return
  elseif actie == "kies" then
    u.keuze[tags.poort] = (not u.keuze[tags.poort]) or nil
    element.toggled = u.keuze[tags.poort] == true
    return
  elseif actie == "kies_zijde" then
    for nr = 1, V.PER_ZIJDE do u.keuze[tags.zijde .. nr] = true end
  elseif actie == "kies_niets" then
    u.keuze = {}
  elseif actie == "zet" then
    -- Bij een fout blijft het venster staan, zodat de keuze niet weg is.
    if not zet(speler, dep, element, tags.modus) then return end
  elseif actie == "bewaar_grens" then
    local r = element.parent
    local keuze = r.item.elem_value
    if not keuze then return speler.print(t("reden_product")) end
    local ok, reden = V.grens(dep.d, keuze.name, keuze.quality, tonumber(r.min.text), tonumber(r.max.text))
    if not ok then return speler.print(t("reden_" .. reden)) end
  elseif actie == "wis_grens" then
    V.wis_grens(dep.d, tags.item, tags.kwaliteit)
  elseif actie == "bestel" then
    local r = element.parent
    local keuze = r.item.elem_value
    if not keuze then return speler.print(t("reden_product")) end
    if not depot.bestel(dep.entity, keuze.name, tonumber(r.aantal.text), tonumber(r.banden.text), keuze.quality) then
      return speler.print(t("reden_bestelling"))
    end
  elseif actie == "annuleer" then
    V.annuleer(dep.d, tags.order)
  end
  M.open(speler)
end

return M
