-- Een uitgang is een splitter op de ring. De afvoerkant heeft altijd een filter:
-- staat er niets besteld aan te komen, dan is dat een item dat nooit op een band ligt.
local M = {}

local NIETS = "rungworks-sortline-niets"

-- `kant` is de afvoerkant: "left" of "right".
function M.dicht(splitter, kant)
  splitter.splitter_filter = { name = NIETS }
  splitter.splitter_output_priority = kant
end

function M.open_voor(splitter, kant, item, kwaliteit)
  splitter.splitter_filter = { name = item, quality = kwaliteit or "normal", comparator = "=" }
  splitter.splitter_output_priority = kant
end

return M
