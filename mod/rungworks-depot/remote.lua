-- Interface voor andere mods (SortLine, later Rail en een logistieke controller) en voor de proeven.
local depot = require("spel.depot")
local V = require("core.voorraad")

remote.add_interface("rungworks-depot", {
  versie = function() return 1 end,
  magazijnen = function()
    local lijst = {}
    for _, dep in pairs(storage.depots) do
      if dep.entity.valid then lijst[#lijst + 1] = dep.entity end
    end
    return lijst
  end,
  -- zijde "a" (boven of links) of "b", nr 1..24, modus nil/"in"/"in_product"/"uit_product"/"bestelling".
  stel_poort = function(e, zijde, nr, modus, item, kwaliteit) return depot.stel_poort(e, zijde .. nr, modus, item, kwaliteit) end,
  grens = function(e, item, min, max, kwaliteit)
    local dep = depot.van(e)
    if not dep then return false, "magazijn" end
    return V.grens(dep.d, item, kwaliteit or "normal", min, max)
  end,
  bestel = function(e, item, aantal, banden, kwaliteit) return depot.bestel(e, item, aantal, banden, kwaliteit) end,
  status = function(e)
    local dep = depot.van(e)
    if not dep then return nil end
    return { overzicht = V.overzicht(dep.d, depot.tel(dep)), orders = dep.d.orders, poorten = dep.d.poorten }
  end,
  instellingen = function(e) return depot.instellingen(e) end,
  zet_instellingen = function(e, t) depot.neem_over(e, t) end,
  kopieer = function(van, naar) depot.kopieer(van, naar) end,
  blauwdruk = function(doel, mapping) depot.blauwdruk(doel, mapping) end,
  get_events = function() return { tekort = "rungworks-depot-tekort" } end,
})
