-- Een scherm voor het hele netwerk.
local controller = require("spel.controller")

local M = {}
local NAAM = "rwl_menu"
M.TABS = { "tekorten", "bestellingen", "storingen", "uitleg" }

local function t(sleutel, ...) return { "rungworks-logistiek." .. sleutel, ... } end

local function ui(speler)
  storage.gui = storage.gui or {}
  storage.gui[speler.index] = storage.gui[speler.index] or { tab = "tekorten" }
  return storage.gui[speler.index]
end

local function knop(ouder, actie, caption, tags)
  tags = tags or {}; tags.rwl = actie
  return ouder.add({ type = "button", caption = caption, tags = tags })
end

local function tekst(ouder, caption, breed)
  local l = ouder.add({ type = "label", caption = caption })
  if breed then l.style.single_line = false; l.style.maximal_width = 560 end
  return l
end

local function plaatje(item, kwaliteit) return "[item=" .. item .. ",quality=" .. (kwaliteit or "normal") .. "]" end

local function sorterstatus()
  if remote.interfaces["rungworks-sortline"] then return remote.call("rungworks-sortline", "status") end
end

local tab = {}

function tab.tekorten(f)
  knop(f, "automatisch", t(storage.automatisch and "automatisch_aan" or "automatisch_uit"))
  if #storage.regels == 0 then return tekst(f, t("geen_tekorten")) end
  local tabel = f.add({ type = "table", column_count = 4 })
  for i, r in ipairs(storage.regels) do
    if r.magazijn and r.magazijn.valid then
      tekst(tabel, plaatje(r.item, r.kwaliteit))
      tekst(tabel, tostring(r.aantal))
      tekst(tabel, t("stand_" .. r.stand))
      knop(tabel, "toon", t("toon"), { regel = i })
    end
  end
end

function tab.bestellingen(f)
  local s = sorterstatus()
  if not s then return tekst(f, t("geen_sorter")) end
  if #s.orders == 0 then return tekst(f, t("geen_bestellingen")) end
  local tabel = f.add({ type = "table", column_count = 2 })
  for _, o in ipairs(s.orders) do
    tekst(tabel, plaatje(o.item, o.kwaliteit))
    tekst(tabel, (o.geleverd or 0) .. " / " .. o.aantal)
  end
end

function tab.storingen(f)
  local s = sorterstatus()
  if not s then return tekst(f, t("geen_sorter")) end
  if not s.storingen or #s.storingen == 0 then return tekst(f, t("geen_storingen")) end
  for _, st in ipairs(s.storingen) do tekst(f, { "rungworks-sortline.storing_" .. st.code }, true) end
end

function tab.uitleg(f)
  for i = 1, 4 do tekst(f, t("stap_" .. i), true) end
end

local function vul(speler, v)
  v.inhoud.clear()
  tab[ui(speler).tab](v.inhoud)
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
  local balk = v.add({ type = "flow", direction = "horizontal" })
  for _, naam in ipairs(M.TABS) do knop(balk, "tab", t("tab_" .. naam), { tab = naam }) end
  knop(balk, "sluit", t("sluiten"))
  v.add({ type = "scroll-pane", name = "inhoud", direction = "vertical" })
  v.inhoud.style.maximal_height = 500
  vul(speler, v)
  speler.opened = v
end

function M.ververs(speler)
  local v = speler.gui.screen[NAAM]
  if v and ui(speler).tab ~= "uitleg" then vul(speler, v) end
end

function M.klik(speler, element)
  local tags, actie = element.tags, element.tags.rwl
  if actie == "tab" then return M.open(speler, tags.tab)
  elseif actie == "sluit" then return M.sluit(speler)
  elseif actie == "toon" then
    local r = storage.regels[tags.regel]
    if r and r.magazijn and r.magazijn.valid then speler.centered_on = r.magazijn end
    return M.sluit(speler)
  elseif actie == "automatisch" then
    storage.automatisch = not storage.automatisch
    controller.ronde()
  end
  M.open(speler)
end

return M
