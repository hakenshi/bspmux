-- Monocle layout plugin for bspmux (focused pane fills 100% of the viewport).
-- Copy to ~/.config/bspmux/plugins/monocle.lua and reload (Alt+Space -> Reload).
--
--   ┌───────────────────────┐
--   │                       │
--   │     focused pane      │
--   │      (100% area)      │
--   └───────────────────────┘
--
-- Cycle panes inside monocle with Alt+h/j/k/l (status bar shows `monocle-lua 2/3`).

bspmux.layout("monocle-lua", function(panes, area)
  for i = 1, #panes do
    if panes[i].focused then
      return { { id = panes[i].id, x = area.x, y = area.y, w = area.w, h = area.h } }
    end
  end
  return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
end)
