-- Gedeelde opstelling: een stuk ring met een uitgang. `stand` bepaalt de druk.
local uitgang = require("__rungworks-sortline__/spel/uitgang")
local east = defines.direction.east

return function(naam, opties)
  return {
    opzet = function(H, p)
      H.vlak()
      p.opstellingen = {}
      for nr, stand in ipairs({ { elke = 1 }, { elke = 40 }, { elke = 1, verstopt = true } }) do
        local y = nr * 6 - 20
        local in_ = H.lijn(0, y, east, 6)
        local split = H.bouw("splitter", 6.5, y + 1, east)
        local door = H.lijn(7, y, east, 6)
        local uit = H.lijn(7, y + 1, east, 6)
        uitgang.dicht(split, "right")
        p.opstellingen[nr] = { stand = stand, begin = in_[1], split = split,
          door = door[#door], uit = uit[#uit], zaad = nr, n = 0, d = {}, u = {} }
      end
    end,
    tik = function(H, p, tick)
      for _, o in ipairs(p.opstellingen) do
        if o.n < 400 and tick % o.stand.elke == 0 then
          for i = 1, 2 do
            local item = (math.floor(o.zaad / 65536) % 2 == 0) and "iron-plate" or "iron-gear-wheel"
            if o.begin.get_transport_line(i).insert_at_back({ name = item, count = 1 }) then
              o.n = o.n + 1
              o.zaad = (o.zaad * 1103515245 + 12345) % 2147483648
            end
          end
        end
        if opties.open then uitgang.open_voor(o.split, "right", "iron-plate") end
        if not o.stand.verstopt then H.leeg(o.door, o.d) end
        H.leeg(o.uit, o.u)
      end
      if tick < 3000 then return false end
      for nr, o in ipairs(p.opstellingen) do
        local platen, wielen = o.u["iron-plate"] or 0, o.u["iron-gear-wheel"] or 0
        local ok
        if opties.open then ok = platen > 0 and wielen == 0 else ok = platen + wielen == 0 end
        -- een proef zonder aanvoer bewijst niets
        if (o.d["iron-gear-wheel"] or 0) == 0 and not o.stand.verstopt then ok = false end
        H.meld(ok, naam .. "-" .. nr, "uit platen=" .. platen .. " wielen=" .. wielen
          .. ", door platen=" .. (o.d["iron-plate"] or 0) .. " wielen=" .. (o.d["iron-gear-wheel"] or 0) .. ", in=" .. o.n)
      end
      return true
    end,
  }
end
