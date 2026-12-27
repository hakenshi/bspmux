-- True clockwise golden-ratio Fibonacci spiral layout plugin for bspmux.
-- Copy to ~/.config/bspmux/plugins/fibonacci.lua and reload (Alt+Space -> Reload).
--
--   ┌───────────────────┬───────────────┐
--   │                   │       2       │
--   │         1         ├─────┬─────────┤
--   │      (61.8%)      │  5  │    3    │
--   │                   ├─────┤         │
--   │                   │  4  │         │
--   └───────────────────┴─────┴─────────┘
--
-- Curls clockwise (Left -> Top -> Right -> Bottom -> Core) by 1/phi (~0.618).

bspmux.layout("fibonacci-lua", function(panes, area, opts)
  local n = #panes
  local rects = {}
  local x, y, w, h = area.x, area.y, area.w, area.h
  local PHI = 618 -- 1 / phi ~= 0.618
  for i = 1, n do
    if i == n then
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y, w = w, h = h }
      break
    end
    local ratio = (i == 1) and opts.master_ratio or PHI
    local side = (i - 1) % 4
    if side == 0 then
      -- Left slice
      local lw = math.max(1, math.floor((w - 1) * ratio / 1000))
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y, w = lw, h = h }
      x = x + lw + 1
      w = w - lw - 1
    elseif side == 1 then
      -- Top slice
      local th = math.max(1, math.floor((h - 1) * ratio / 1000))
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y, w = w, h = th }
      y = y + th + 1
      h = h - th - 1
    elseif side == 2 then
      -- Right slice (curls inward left)
      local rw = math.max(1, math.floor((w - 1) * ratio / 1000))
      local lw = math.max(1, w - rw - 1)
      rects[#rects + 1] = { id = panes[i].id, x = x + lw + 1, y = y, w = w - lw - 1, h = h }
      w = lw
    else
      -- Bottom slice (curls inward up)
      local bh = math.max(1, math.floor((h - 1) * ratio / 1000))
      local th = math.max(1, h - bh - 1)
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y + th + 1, w = w, h = h - th - 1 }
      h = th
    end
  end
  return rects
end)
