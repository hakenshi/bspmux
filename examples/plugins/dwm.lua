-- dwm-style Master + Stack layout plugin for bspmux.
-- Copy to ~/.config/bspmux/plugins/dwm.lua and reload (Alt+Space -> Reload).
--
--   ┌──────────────┬────────┐
--   │              │   2    │
--   │      1       ├────────┤
--   │   (master)   │   3    │
--   └──────────────┴────────┘
--
-- Resize master width live with Alt+Ctrl+h/l; promote a stack pane with Alt+Shift+h.

bspmux.layout("dwm", function(panes, area, opts)
  local n = #panes
  if n == 1 then
    return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
  end
  local mw = math.max(1, math.floor((area.w - 1) * opts.master_ratio / 1000))
  local sx = area.x + mw + 1
  local sw = area.w - mw - 1

  local rects = {
    { id = panes[1].id, x = area.x, y = area.y, w = mw, h = area.h },
  }
  local stack_n = n - 1
  local base_h = math.floor((area.h - (stack_n - 1)) / stack_n)
  local cy = area.y
  for i = 2, n do
    local h = (i == n) and (area.y + area.h - cy) or base_h
    if h < 1 then h = 1 end
    rects[#rects + 1] = { id = panes[i].id, x = sx, y = cy, w = sw, h = h }
    cy = cy + h + 1
  end
  return rects
end)
