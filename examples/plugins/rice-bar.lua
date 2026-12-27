-- Full UI & modular top-bar customization example for bspmux.
-- Copy to ~/.config/bspmux/plugins/rice-bar.lua and reload (Alt+Space -> Reload).
--
-- Demonstrates:
--   - Top status bar with 3 slots (left / center / right)
--   - Custom Lua modules with multi-span pills (fg / bg / bold) and mouse `on_click`
--   - Full UI styling: heavy dividers, rounded borders on modals/popups, top-aligned palette
--   - Floating overlay widget anchored anywhere on the layout

-- 1. Theme palette (Catppuccin Mocha inspired + transparent bar)
bspmux.theme({
  accent         = "#cba6f7",
  border_dim     = "#45475a",
  bar_bg         = "transparent",
  bar_fg         = "#bac2de",
  bar_dim        = "#6c7086",
  bar_active_fg  = "#cdd6f4",
  session_bg     = "#313244",
  session_fg     = "#cba6f7",
  root_fg        = "#89dceb",
  warn_fg        = "#f9e2af",
  modal_bg       = "#1e1e2e",
  modal_foot_bg  = "#181825",
  modal_input_bg = "#313244",
  modal_sel_bg   = "#45475a",
})

-- 2. Global UI chrome: dividers, modals, popups & optional outer gaps
bspmux.ui({
  dividers            = "heavy",   -- "thin" | "heavy" | "double" | "dashed" | "none"
  modal_align         = "top",     -- "center" | "top" | "bottom"
  modal_border        = "rounded", -- "none" | "rounded" | "sharp"
  modal_width         = 70,
  palette_title       = "bspmux",
  palette_placeholder = "Type a command, session, or layout...",
  palette_prompt      = "❯ ",
  popup_border        = "rounded",
  popup_title_bar     = true,
  outer_gap_x         = 0,
  outer_gap_y         = 0,
})

-- 3. Custom clickable bar modules
bspmux.module("layout_pill", {
  render = function(ctx)
    return {
      { text = " " .. ctx.layout .. " ", fg = "#1e1e2e", bg = "#cba6f7", bold = true },
      { text = " " .. ctx.pane_count .. "p ", fg = "#cdd6f4", bg = "#313244" },
    }
  end,
  on_click = function(ctx)
    bspmux.cycle_layout()
  end,
})

bspmux.module("new_pane_btn", {
  render = function()
    return { text = " + ", fg = "#1e1e2e", bg = "#a6e3a1", bold = true }
  end,
  on_click = function()
    bspmux.split()
  end,
})

-- 4. Compose the 3-slot bar (left / center / right) at the top of the screen
bspmux.bar({
  position  = "top", -- "bottom" | "top" | "none"
  separator = "  ",
  padding   = 1,
  left      = { "session", "layout_pill", "new_pane_btn", "toast" },
  center    = { "workspaces" },
  right     = { "root", "clock" },
})

-- 5. Optional floating overlay widget anchored anywhere on the layout
bspmux.widget("zoom_hud", {
  anchor   = "bottom_right",
  offset_x = -1,
  offset_y = 0,
  render   = function(ctx)
    return { text = " " .. ctx.session .. ":" .. ctx.workspace .. " [" .. ctx.layout .. "] ", fg = "#89dceb", bg = "#1e1e2e", bold = true }
  end,
  on_click = function()
    bspmux.cycle_layout()
  end,
})
