# `bspmux` Lua Configuration &amp; Plugin API

`bspmux` embeds a Lua 5.1 virtual machine (`pkg/lua`) directly inside its native binary — **no external shared libraries, no plugin manager required**.

Everything is optional: with no config files present, `bspmux` runs with sensible zero-leader defaults.

---

## Discovery &amp; Hot Reload

On startup (and whenever you trigger reload), `bspmux` loads files from `$XDG_CONFIG_HOME/bspmux` (default `~/.config/bspmux`):

```text
~/.config/bspmux/
├── init.lua           # 1. Evaluated first (personal config, theme, options, binds)
└── plugins/
    ├── dwm.lua        # 2. Every *.lua file in plugins/ auto-loaded in alphabetical order
    ├── fibonacci.lua  #    (hidden dotfiles like .draft.lua are ignored)
    └── dev.lua
```

- **Hot reload live:** open the Command Palette (`Alt+Space`) and select **`Reload init.lua & plugins`**, or call `bspmux.reload()` from any keybind or hook.
- **Error isolation:** syntax or runtime errors in `init.lua` or any plugin are surfaced cleanly as a status-bar toast without crashing your running panes or sessions.

---

## What You Can Build with Lua

| Capability | Function | Examples |
|---|---|---|
| **Custom Themes** | `bspmux.theme(tbl)` | Full color palettes (`#RRGGBB` or `"transparent"`) for dividers, status bar, session badge, and modals |
| **Modular 3-Slot Bar** | `bspmux.bar(tbl)` | Move the bar to `"top"`, `"bottom"`, or `"none"`, and arrange built-in or custom modules in `left` / `center` / `right` slots |
| **Clickable Bar Modules** | `bspmux.module(name, spec)` | Build multi-span colored pills (`fg`, `bg`, `bold`) with live `on_click(ctx)` mouse actions — or override built-in modules |
| **Full UI Chrome** | `bspmux.ui(tbl)` | Customize divider glyphs (`thin`, `heavy`, `double`, `dashed`, `none`), modal alignment/borders/titles, popup borders, and outer gaps |
| **Floating Overlay Widgets** | `bspmux.widget(name, spec)` | Anchor custom clickable HUD pills anywhere on the viewport (`top_right`, `bottom_right`, `top_center`, `abs`, ...) |
| **Behavior &amp; UI Tuning** | `bspmux.options(tbl)` | Default shell, default layout, master ratio, resize step, popup dimensions, clock/host visibility, auto-revive |
| **Keybinds &amp; Scratchpad Popups** | `bspmux.bind(combo, target, opts?)` | Floating centered `lazygit`/`btop` popups, command splits, or multi-step Lua callbacks |
| **Custom Tiling Layouts** | `bspmux.layout(name, fn)` | Write `dwm` Master+Stack, `monocle`, golden-ratio `fibonacci`, 3-column `centered`, or any tiling geometry |
| **Command Palette Actions** | `bspmux.command(title, target, opts?)` | Add fuzzy-searchable workflows to `Alt+Space` under custom categories |
| **Reactive Status Bar Widgets** | `bspmux.status(fn_or_str)` | Live pane counters, layout badges, workspace indicators, or custom colored segments |
| **Lifecycle Event Hooks** | `bspmux.on(event, fn)` | React to splits, closes, workspace/session switches, root changes, layout changes, and reloads |
| **Multiplexer Automation** | `bspmux.split`, `send_keys`, `set_layout`, ... | Script entire workspace setups, test runners, and macro sequences imperatively |

---

## 1. Themes (`bspmux.theme`)

Pass any subset of keys using `"#RRGGBB"` hex colors or `"transparent"` / `"default"`:

```lua
bspmux.theme({
  accent     = "#50dc78",     -- alias for border_active
  bar_bg     = "transparent", -- inherits terminal background / compositor blur
  session_bg = "#223e2e",
  session_fg = "#70ee94",
  root_fg    = "#74c2d6",
})
```

### Supported Theme Keys

| Key | Default | Used For |
|---|---|---|
| `accent` / `border_active` | `#50dc78` | Focused pane dividers, active workspace number, modal accent bar |
| `border_dim` | `#424754` | Unfocused pane dividers &amp; status bar separators |
| `bar_bg` | `transparent` | Status bar background |
| `bar_fg` | `#a6aec0` | Status bar default foreground |
| `bar_dim` | `#687082` | Inactive workspaces, clock &amp; hostname |
| `bar_active_fg` | `#ecf0f8` | Active workspace label |
| `session_bg` | `#223e2e` | Session pill background |
| `session_fg` | `#70ee94` | Session pill text |
| `root_fg` | `#74c2d6` | Workspace root path indicator |
| `warn_fg` | `#ecba58` | Toast notifications &amp; scrollback offset badge |
| `modal_bg` | `#181a21` | Command Palette, Session Switcher &amp; Prompt card background |
| `modal_foot_bg` | `#12141a` | Modal footer &amp; popup header bar |
| `modal_input_bg` | `#20232d` | Modal search / text input box |
| `modal_sel_bg` | `#2a3e34` | Selected row highlight in modals |
| `modal_fg` | `#e8ecf4` | Primary modal text |
| `modal_muted` | `#767e92` | Secondary modal detail text |
| `modal_faint` | `#52596a` | Hints, placeholders &amp; shortcut labels |

---

## 2. Options (`bspmux.options`)

```lua
bspmux.options({
  shell            = "/usr/bin/fish",
  layout           = "bsp",  -- "bsp", "master", "monocle", "fibonacci", or custom Lua layout
  master_ratio     = 550,    -- 100..900 (initial master ratio for master/fibonacci/Lua layouts)
  split_step       = 50,     -- 10..400 (keyboard resize delta out of 1000)
  save_debounce_ms = 150,    -- 20..5000 (debounce delay for resize saves)
  status_bar       = true,
  status_clock     = true,
  status_host      = true,
  auto_revive      = true,   -- re-launch foreground apps recorded in session snapshots
  scrollback       = 2000,   -- 100..100000 scrollback lines retained per pane
  popup_width      = 82,     -- 30..100 (% of terminal width)
  popup_height     = 80,     -- 30..100 (% of terminal height)
})
```

Top-level alias `set_shell("/usr/bin/fish")` (or `bspmux.set_shell(...)`) is also supported.

---

## 3. Keybinds &amp; Scratchpad Popups (`bspmux.bind`)

`bspmux.bind(combo, target, opts?)` (also available as top-level `bind(...)`) registers a keybind that appears both as a direct shortcut and inside the Command Palette (`Alt+Space`).

- **`combo`:** `+`-separated modifiers (`alt`, `ctrl`, `shift`, `super`) + key (`a-z`, `0-9`, `enter`, `space`, `tab`, `esc`, `backspace`, `up/down/left/right`, `pgup/pgdn`, `home/end/del`, `f1..f12`).
- **`target`:**
  - A **command string** (e.g. `"lazygit"` or `"git log --oneline"`),
  - An **argv table** (e.g. `{ "nvim", "+checkhealth" }`), or
  - A **Lua callback `function(ctx)`** that calls any imperative `bspmux.*` actions.
- **`opts` (optional table):**
  - `mode`: `"split"` (default) or `"popup"` (centered floating scratchpad; press the same combo again to toggle closed)
  - `stay`: `false` (default — pane closes when command exits) or `true` (drops into `$SHELL` on exit)
  - `cwd`: explicit directory override (supports `~`; defaults to workspace root → focused pane `/proc` cwd)
  - `label`: display title shown in the popup header and Command Palette

```lua
-- Floating scratchpad popups
bspmux.bind("alt+g", "lazygit", { mode = "popup", label = "Lazygit" })
bspmux.bind("alt+b", "btop",    { mode = "popup", label = "System Monitor" })

-- Split commands
bspmux.bind("alt+n", "nvim")
bspmux.bind("alt+t", { "fish", "-i" }, { stay = true, cwd = "~/projects" })

-- Lua callback bind
bspmux.bind("alt+x", function(ctx)
  bspmux.send_keys("clear && git status\r")
  bspmux.toast("git status in " .. ctx.cwd)
end, { label = "Quick Git Status" })
```

---

## 4. Custom Auto-Tiling Layouts (`bspmux.layout`)

`bspmux.layout(name, fn)` registers a custom auto-tiling layout (or overrides a built-in one). Every registered layout automatically:

1. Shows up in **`Alt+Space` → Layouts** and in the **`Alt+w`** layout cycle.
2. Receives live workspace resize changes via `opts.master_ratio` (`Alt+Ctrl+h/l`).
3. Gets **connected Unicode dividers (`│ ─ ├ ┤ ┬ ┴ ┼`)** and **emerald focus highlight** inferred automatically from 1-cell gaps between returned rectangles.
4. Supports directional focus (`Alt+h/j/k/l`), swapping (`Alt+Shift+h/j/k/l`), and mouse clicking out of the box (single-pane layouts like monocle automatically cycle prev/next pane on `Alt+h/j/k/l`).

### Function Signature

```lua
bspmux.layout("my-layout", function(panes, area, opts)
  -- panes: 1-based array of { id = <integer>, focused = <boolean> }
  -- area:  { x = 0, y = 0, w = <cols>, h = <rows> }
  -- opts:  { master_ratio = <100..900> }
  --
  -- Return a 1-based array of rectangles (leave a 1-cell gap wherever you want a divider):
  --   { { id = pane.id, x = ..., y = ..., w = ..., h = ... }, ... }
  --   Set `hidden = true` or omit a pane to hide it (as in monocle).
end)
```

### Ready-to-Use Layout Plugins

Standalone plugins ready to drop into `~/.config/bspmux/plugins/`:

- [`examples/plugins/dwm.lua`](../examples/plugins/dwm.lua) — dwm Master + Stack
- [`examples/plugins/fibonacci.lua`](../examples/plugins/fibonacci.lua) — clockwise golden-ratio (`0.618`) Fibonacci spiral
- [`examples/plugins/monocle.lua`](../examples/plugins/monocle.lua) — full-screen Monocle
- [`examples/plugins/centered.lua`](../examples/plugins/centered.lua) — 3-column Centered Master

#### True Golden-Ratio Fibonacci Spiral (`Left → Top → Right → Bottom → Core`, `1/φ ≈ 0.618`)

```text
┌───────────────────┬───────────────┐
│                   │       2       │
│                   │               │
│         1         ├─────┬─────────┤
│      (61.8%)      │  5  │         │
│                   ├─────┤    3    │
│                   │  4  │         │
└───────────────────┴─────┴─────────┘
```

```lua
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
    if side == 0 then      -- Left
      local lw = math.max(1, math.floor((w - 1) * ratio / 1000))
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y, w = lw, h = h }
      x, w = x + lw + 1, w - lw - 1
    elseif side == 1 then  -- Top
      local th = math.max(1, math.floor((h - 1) * ratio / 1000))
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y, w = w, h = th }
      y, h = y + th + 1, h - th - 1
    elseif side == 2 then  -- Right (curls inward left)
      local rw = math.max(1, math.floor((w - 1) * ratio / 1000))
      local lw = math.max(1, w - rw - 1)
      rects[#rects + 1] = { id = panes[i].id, x = x + lw + 1, y = y, w = w - lw - 1, h = h }
      w = lw
    else                   -- Bottom (curls inward up)
      local bh = math.max(1, math.floor((h - 1) * ratio / 1000))
      local th = math.max(1, h - bh - 1)
      rects[#rects + 1] = { id = panes[i].id, x = x, y = y + th + 1, w = w, h = h - th - 1 }
      h = th
    end
  end
  return rects
end)
```

---

## 5. Command Palette Entries (`bspmux.command`)

Register custom fuzzy-searchable entries in `Alt+Space` without taking up a keybind:

```lua
bspmux.command("Run Test Suite", function(ctx)
  bspmux.split("blood test", { stay = true })
  bspmux.toast("Testing in " .. ctx.cwd)
end, {
  category = "Dev",        -- palette section heading (default: "Plugins")
  detail   = "auto-split", -- muted right-hand description
  shortcut = "",           -- optional display hint
})
```

You can also pass a command string or argv table directly with `mode = "popup"` / `"split"`, `stay`, and `cwd`.

---

## 6. Modular Status Bar, Custom Modules &amp; Floating Widgets

Customize the entire status bar layout (Waybar-style `left` / `center` / `right` slots at the top, bottom, or hidden) and place floating overlay widgets anywhere on screen. See [`examples/plugins/rice-bar.lua`](../examples/plugins/rice-bar.lua) for a full working example.

### Bar Layout (`bspmux.bar`)

```lua
bspmux.bar({
  position  = "top",    -- "bottom" (default) | "top" | "none"
  separator = "  ",     -- string inserted between non-empty modules
  padding   = 1,        -- horizontal edge padding in cells
  left      = { "session", "layout_pill", "toast" },
  center    = { "workspaces" },
  right     = { "root", "cwd", "clock" },
})
```

**Built-in bar modules:**

| Module | Displays | Interactive |
|---|---|---|
| `"session"` | Active session pill | Click opens Session Switcher |
| `"workspaces"` | Workspace tabs (`1:nvim  2:fish`) | Click switches workspace |
| `"layout"` | Active non-BSP layout badge (e.g. `master`, `monocle 2/3`) | Click cycles layout |
| `"root"` | Pinned workspace root (`~/projects/bspmux`) | — |
| `"cwd"` | Focused pane live working directory | — |
| `"panes"` | Active workspace pane count (`3 panes`) | — |
| `"zoom"` | `ZOOM` badge when zoomed | — |
| `"scroll"` | Scrollback offset (`-42L`) when scrolled | — |
| `"plugins"` | Segments registered via `bspmux.status(...)` | — |
| `"toast"` | Transient notifications | — |
| `"clock"` | Local date &amp; time | — |
| `"host"` | Machine hostname | — |

### Custom Clickable Modules (`bspmux.module`)

Register a named module (or override any built-in module name) returning a string, a styled span `{ text, fg?, bg?, bold? }`, or an array of styled spans:

```lua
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
```

### Global UI Chrome (`bspmux.ui`)

Style dividers, Command Palette / Session Switcher / Prompts, floating popups, and viewport gaps:

```lua
bspmux.ui({
  dividers            = "heavy",   -- "thin" | "heavy" | "double" | "dashed" | "none"
  modal_align         = "top",     -- "center" | "top" | "bottom"
  modal_border        = "rounded", -- "none" | "rounded" | "sharp"
  modal_width         = 70,        -- 32..160 columns
  palette_title       = "bspmux",
  palette_placeholder = "Search commands, sessions, layouts...",
  palette_prompt      = "❯ ",
  popup_border        = "rounded", -- "none" | "rounded" | "sharp"
  popup_title_bar     = true,      -- show/hide popup top header bar
  outer_gap_x         = 0,         -- 0..16 horizontal viewport padding
  outer_gap_y         = 0,         -- 0..8 vertical viewport padding (or `outer_gap = N`)
  dim_inactive        = true,      -- dim unfocused panes so the active window stands out immediately
})
```

### Floating Overlay Widgets (`bspmux.widget`)

Place styled, clickable widgets anywhere on the viewport — even when the status bar is hidden (`bar = { position = "none" }`):

```lua
bspmux.widget("corner_hud", {
  anchor   = "bottom_right", -- "top_left" | "top_center" | "top_right" | "bottom_left" | "bottom_center" | "bottom_right" | "abs"
  offset_x = -1,             -- fine-tune column offset (or set `x`, `y` when `anchor = "abs"`)
  offset_y = 0,
  render   = function(ctx)
    return { text = " " .. ctx.session .. " [" .. ctx.layout .. "] ", fg = "#89dceb", bg = "#1e1e2e", bold = true }
  end,
  on_click = function()
    bspmux.cycle_layout()
  end,
})
```

### Quick Status Segments (`bspmux.status`)

For simple additive segments inside the built-in `"plugins"` slot, `bspmux.status(fn_or_str)` continues to work out of the box:

```lua
bspmux.status(function(ctx)
  if ctx.pane_count <= 1 then return "" end
  return { text = ctx.pane_count .. " panes", color = "#74c2d6" }
end)
```

---

## 7. Lifecycle Hooks (`bspmux.on`)

Subscribe to multiplexer events with `bspmux.on(event, function(ctx) ... end)`:

| Event | Fired When |
|---|---|
| `"startup"` | Initial session and plugins finish loading |
| `"pane_split"` | A new pane is spawned into the active workspace |
| `"pane_close"` | A pane is closed (while `bspmux` stays running) |
| `"workspace_switch"` | Active workspace changes (or a new workspace is created) |
| `"workspace_root_change"` | Workspace root is pinned, edited, or cleared |
| `"layout_change"` | Workspace auto-tiling layout changes (`Alt+w`, palette, or `bspmux.set_layout`) |
| `"session_switch"` | Active session switches (or a new session is created) |
| `"config_reload"` | `init.lua` and `plugins/*.lua` finish hot-reloading |

```lua
bspmux.on("layout_change", function(ctx)
  bspmux.toast("layout -> " .. ctx.layout .. " (" .. ctx.pane_count .. " panes)")
end)
```

---

## 8. Context Object (`ctx`) &amp; Imperative Actions

Every callback, hook, and status widget receives `ctx`:

| Field | Type | Meaning |
|---|---|---|
| `ctx.session` | `string` | Active session name (e.g. `"0"`, `"work"`) |
| `ctx.workspace` | `number` | Active workspace number (`1..9`) |
| `ctx.workspace_name` | `string` | Active workspace label (custom name or active process) |
| `ctx.workspace_root` | `string` | Pinned workspace root path (or `""` if unset) |
| `ctx.layout` | `string` | Active workspace layout name (`"bsp"`, `"master"`, `"dwm"`, ...) |
| `ctx.cwd` | `string` | Focused pane's live working directory |
| `ctx.pane_count` | `number` | Number of panes in the active workspace |
| `ctx.cols` / `ctx.rows` | `number` | Terminal dimensions in cells |

### Imperative Actions (callable from any callback or hook)

| Action | Effect |
|---|---|
| `bspmux.toast(msg)` | Show a 3-second notification in the status bar |
| `bspmux.split(cmd?, opts?)` | Auto-split focused pane running `cmd` (or `$SHELL`); `opts`: `{ cwd, stay }` |
| `bspmux.popup(cmd, opts?)` | Open a centered floating scratchpad popup; `opts`: `{ label, cwd, stay }` |
| `bspmux.close_pane()` | Close focused pane (or open popup) |
| `bspmux.zoom()` | Toggle fullscreen zoom on focused pane |
| `bspmux.set_layout(name)` | Switch active workspace to a built-in or Lua layout |
| `bspmux.cycle_layout()` | Cycle to the next available layout |
| `bspmux.switch_workspace(n)` | Switch to (or create) workspace `1..9` |
| `bspmux.switch_session(name)` | Switch to (or create) a named session |
| `bspmux.new_session()` | Create and switch to the next auto-numbered session |
| `bspmux.set_root(path)` | Pin active workspace root directory |
| `bspmux.clear_root()` | Clear active workspace root (revert to inheriting focused pane cwd) |
| `bspmux.rename_workspace(name)` | Rename active workspace (`""` resets to dynamic process name) |
| `bspmux.rename_session(name)` | Rename active session cleanly on disk and in memory |
| `bspmux.send_keys(text)` | Write raw bytes/keys directly to the focused pane's PTY (use `"\r"` for Enter) |
| `bspmux.reload()` | Hot-reload `init.lua` and `plugins/*.lua` |
| `bspmux.quit()` | Save all sessions atomically and exit cleanly |
