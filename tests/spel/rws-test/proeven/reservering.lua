-- Verdwijnt het gereserveerde product uit de kist, dan mag de arm niet eeuwig blijven wachten.
return {
  opzet = function(H, p)
    local t = H.sorter({ uitgangen = { { x = -8 }, { x = -2 } } })
    p.t = t
    p.stock, p.arm = H.bron(t, 0, "stock", { ["iron-plate"] = 1 })
    H.sl("bestel", t.uit[1].kist, "iron-plate", 5)
  end,
  tik = function(H, p, tick)
    if not p.leeg and not p.arm.disabled_by_script and not p.arm.held_stack.valid_for_read then
      p.leeg = tick
      local inv = p.stock.get_inventory(defines.inventory.chest)
      inv.clear(); inv.insert({ name = "copper-plate", count = 50 })
      H.sl("bestel", p.t.uit[2].kist, "copper-plate", 5)
    end
    if tick < 6000 then return false end
    local n = H.tel(p.t.uit[2].kist, "copper-plate")
    H.meld(p.leeg ~= nil and n >= 5, "reservering-vrijgegeven", "leeg op " .. tostring(p.leeg) .. " koper=" .. n)
    return true
  end,
}
