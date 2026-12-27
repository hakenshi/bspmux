-- 3-column Centered Master layout plugin for bspmux (great for ultrawide terminals).
-- Copy to ~/.config/bspmux/plugins/centered.lua and reload (Alt+Space -> Reload).
--
--   ┌──────┬──────────────┬──────┐
--   │  2   │              │  3   │
--   ├──────┤      1       ├──────┤
--   │  4   │   (master)   │  5   │
--   └──────┴──────────────┴──────┘
--
-- Resize center column width live with Alt+Ctrl+h/l.

bspmux.layout("centered", function(panes, area, opts)
  local n = #panes
  if n == 1 then
    return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
  end
  if n == 2 then
    local mw = math.max(1, math.floor((area.w - 1) * opts.master_ratio / 1000))
    return {
      { id = panes[1].id, x = area.x, y = area.y, w = mw, h = area.h },
      { id = panes[2].id, x = area.x + mw + 1, y = area.y, w = area.w - mw - 1, h = area.h },
    }
  end
  local cw = math.max(1, math.floor((area.w - 2) * opts.master_ratio / 1000))
  local side_total = area.w - 2 - cw
  local lw = math.max(1, math.floor(side_total / 2))
  local rw = math.max(1, side_total - lw)
  local cx = area.x + lw + 1
  local rx = cx + cw + 1

  local rects = {
    { id = panes[1].id, x = cx, y = area.y, w = cw, h = area.h },
  }
  local left_ids, right_ids = {}, {}
  for i = 2, n do
    if i % 2 == 0 then
      left_ids[#left_ids + 1] = panes[i].id
    else
      right_ids[#right_ids + 1] = panes[i].id
    end
  end
  local function stack_col(ids, col_x, col_w)
    local cnt = #ids
    local bh = math.floor((area.h - (cnt - 1)) / cnt)
    local cy = area.y
    for i = 1, cnt do
      local hh = (i == cnt) and (area.y + area.h - cy) or bh
      if hh < 1 then hh = 1 end
      rects[#rects + 1] = { id = ids[i], x = col_x, y = cy, w = col_w, h = hh }
      cy = cy + hh + 1
    end
  end
  stack_col(left_ids, area.x, lw)
  stack_col(right_ids, rx, rw)
  return rects
end)
