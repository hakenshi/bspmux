-- Example multi-layout plugin for bspmux.
-- Copy to ~/.config/bspmux/plugins/layouts.lua and reload (Alt+Space -> Reload).
--
-- Every layout registered via `bspmux.layout(name, fn)` automatically:
--   - Appears in the Command Palette (Alt+Space -> Layouts) and Alt+w cycle
--   - Receives `panes` ({ { id = N, focused = bool }, ... }), `area` ({ x, y, w, h }),
--     and `opts` ({ master_ratio = 100..900 }, adjustable live with Alt+Ctrl+h/l)
--   - Gets 1-cell Unicode dividers (│ ─ ├ ┤ ┬ ┴ ┼) + focus highlight inferred automatically

-- 1. dwm-style Master + Stack (master on left, stack vertically on right)
bspmux.layout("dwm", function(panes, area, opts)
  local n = #panes
  if n == 1 then
    return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
  end
  local mw = math.floor((area.w - 1) * opts.master_ratio / 1000)
  if mw < 1 then mw = 1 end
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

-- 2. Monocle (focused pane fills 100%; Alt+h/j/k/l cycles panes)
bspmux.layout("monocle-lua", function(panes, area)
  for i = 1, #panes do
    if panes[i].focused then
      return { { id = panes[i].id, x = area.x, y = area.y, w = area.w, h = area.h } }
    end
  end
  return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
end)

-- 3. True Golden-Ratio Fibonacci Spiral (clockwise: Left -> Top -> Right -> Bottom -> Core)
--    ┌───────────────────┬───────────────┐
--    │                   │       2       │
--    │         1         ├─────┬─────────┤
--    │      (61.8%)      │  5  │    3    │
--    │                   ├─────┤         │
--    │                   │  4  │         │
--    └───────────────────┴─────┴─────────┘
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
      -- Right slice (curls inward to the left)
      local rw = math.max(1, math.floor((w - 1) * ratio / 1000))
      local lw = math.max(1, w - rw - 1)
      rects[#rects + 1] = { id = panes[i].id, x = x + lw + 1, y = y, w = w - lw - 1, h = h }
      w = lw
    else
      -- Bottom slice (curls inward upward)
      local bh = math.max(1, math.floor((h - 1) * ratio / 1000))
      local th = math.max(1, h - bh - 1)
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y + th + 1, w = w, h = h - th - 1 }
      h = th
    end
  end
  return rects
end)

-- 4. Centered Master (3 columns for ultrawide terminals: left stack | center master | right stack)
bspmux.layout("centered", function(panes, area, opts)
  local n = #panes
  if n == 1 then
    return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
  end
  if n == 2 then
    local mw = math.floor((area.w - 1) * opts.master_ratio / 1000)
    return {
      { id = panes[1].id, x = area.x, y = area.y, w = mw, h = area.h },
      { id = panes[2].id, x = area.x + mw + 1, y = area.y, w = area.w - mw - 1, h = area.h },
    }
  end
  local cw = math.floor((area.w - 2) * opts.master_ratio / 1000)
  local side_total = area.w - 2 - cw
  local lw = math.floor(side_total / 2)
  local rw = side_total - lw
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
      rects[#rects + 1] = { id = ids[i], x = col_x, y = cy, w = col_w, h = hh }
      cy = cy + hh + 1
    end
  end
  stack_col(left_ids, area.x, lw)
  stack_col(right_ids, rx, rw)
  return rects
end)

-- Optional quick-switch Command Palette shortcut & lifecycle notification
bspmux.on("layout_change", function(ctx)
  bspmux.toast("layout -> " .. ctx.layout .. " (" .. ctx.pane_count .. " panes)")
end)
