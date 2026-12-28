-- Pywal template for bspmux.
-- Place at: ~/.config/wal/templates/colors-bspmux.lua
-- Link:     mkdir -p ~/.config/bspmux/plugins
--           ln -sf ~/.cache/wal/colors-bspmux.lua ~/.config/bspmux/plugins/00_pywal.lua
--
-- Whenever you run `wal`, ~/.cache/wal/colors-bspmux.lua is regenerated automatically.
-- Reload live inside bspmux via Alt+Space -> "Reload init.lua & plugins".

bspmux.theme({{
  accent         = "{color6}",
  border_dim     = "{color1}",
  bar_bg         = "transparent",
  bar_fg         = "{color7}",
  bar_dim        = "{color8}",
  bar_active_fg  = "{foreground}",
  session_bg     = "{color1}",
  session_fg     = "{background}",
  root_fg        = "{color4}",
  warn_fg        = "{color3}",
  modal_bg       = "{background}",
  modal_foot_bg  = "{color0}",
  modal_input_bg = "{color1}",
  modal_sel_bg   = "{color2}",
  modal_fg       = "{foreground}",
  modal_muted    = "{color8}",
  modal_faint    = "{color1}",
}})
