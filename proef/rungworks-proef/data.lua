local toetsen = {
  info = "CONTROL + SHIFT + I",
  script = "CONTROL + SHIFT + U",
  draad = "CONTROL + SHIFT + D",
  volg = "CONTROL + SHIFT + V",
  splitter = "CONTROL + SHIFT + S",
  arm = "CONTROL + SHIFT + G",
  meet = "CONTROL + SHIFT + M",
  stop = "CONTROL + SHIFT + X",
}
for naam, toets in pairs(toetsen) do
  data:extend({ { type = "custom-input", name = "rwp-" .. naam, key_sequence = toets } })
end
