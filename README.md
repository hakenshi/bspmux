<div align="center">

# bspmux

**A lean, zero-leader-key, BSP tiling terminal multiplexer written in [Blood](https://github.com/anomalyco/blood).**

[![Built with Blood](https://img.shields.io/badge/built%20with-Blood%200.0.25-50dc78?style=flat-square&logoColor=white)](https://github.com/anomalyco/blood)
[![Binary Size](https://img.shields.io/badge/binary-2.7%20MB%20native-74c2d6?style=flat-square)](#install)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-1e222d?style=flat-square)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-828ca2?style=flat-square)](LICENSE)

[Features](#features) · [Highlights](#highlights) · [Keybindings](#keybindings) · [Workspaces &amp; Sessions](#workspaces--sessions) · [Lua Plugin API](#lua-config--plugin-api) · [Install](#install)

<br>

![bspmux real terminal demo](docs/demo.gif)

<sub>Real live capture of <code>bspmux</code> running Neovim, Fish, <code>blood test</code>, BSP splits, workspace root, Command Palette, and Lua popup binds.</sub>

</div>

---

## Philosophy

**`bspmux`** brings the ergonomics of a **binary space partitioning tiling window manager** directly into your terminal — no leader-key chords, no modal command lines, no external plugin managers, and no background daemon overhead.

Everything compiles into a single **2.7 MB** native binary linking only `libc.so.6`, with compile-time linear PTY ownership (zero leaked descriptors or orphaned child processes) and a built-in Lua runtime for themes, hooks, status widgets, and plugins.

---

## Features

### 1. Multi-Layout Auto-Tiling &amp; Spartan Status Bar

Press `Alt+Enter` to split automatically and `Alt+w` (or `Alt+Space` → **Layouts**) to switch layouts per workspace on the fly:

- **`bsp`** — alternating binary spiral (`Vertical → Horizontal → Vertical → Horizontal`) with per-split ratios
- **`master`** — dwm-style Master + Stack with adjustable master ratio (`Alt+Ctrl+h/l` or mouse divider drag)
- **`monocle`** — focused pane fills 100% of the screen (`Alt+h/j/k/l` cycles panes, status bar shows `monocle 2/3`)
- **`fibonacci`** — true clockwise golden-ratio spiral (`Left → Top → Right → Bottom`, curling inward by `1/φ ≈ 0.618`)
- **Custom Lua layouts** — write any tiling algorithm in ~15 lines of Lua via `bspmux.layout(name, fn)` (connected `│ ─ ├ ┤ ┬ ┴ ┼` dividers and emerald focus highlights are inferred automatically!)

![BSP Auto-Tiling and Status Bar](docs/screenshot-tiling.png)

---

### 2. Fuzzy Command Palette &amp; Instant Session Switcher

Zero cryptic command prompts. Press `Alt+Space` to open a centered borderless fuzzy Command Palette grouped by **Sessions**, **Workspaces**, **Pane**, **Binds**, **Plugins**, and **System** — or press `Alt+s` to jump straight to the Session Switcher (`Ctrl+n` new, `Ctrl+r` rename, `Ctrl+d` delete). Open sessions stay live in memory for instant switching.

![Fuzzy Command Palette](docs/screenshot-palette.png)

---

### 3. Workspace Root &amp; Native `/proc` Session Revive

Press `Alt+d` to pin a **Workspace Root** per workspace — or leave it unset to inherit the focused pane's live `/proc/<PID>/cwd` automatically. Every layout mutation writes atomically to `~/.local/share/bspmux/sessions/`, so relaunching `bspmux` from anywhere restores your workspaces, splits, working directories, and running foreground applications automatically.

![Workspace Root Prompt](docs/screenshot-root.png)

---

### 4. Embedded Lua Config, Plugins &amp; Scratchpad Popups

Works with zero configuration out of the box. When you want custom themes, behavior options, Command Palette actions, reactive status bar widgets, lifecycle hooks, or floating scratchpad popups, drop `~/.config/bspmux/init.lua` and any files into `~/.config/bspmux/plugins/*.lua` — evaluated by Blood's built-in `pkg/lua` VM with automatic discovery and live hot-reload.

![Lua Floating Scratchpad Popup](docs/screenshot-popup.png)

---

## Highlights

| Capability | Details |
|---|---|
| **Zero-Leader Ergonomics** | Direct `Alt+*` bindings for splits, layout cycling (`Alt+w`), focus, swap, resize, zoom, workspaces, palette, and session switching — `0 ms` Escape latency for editors. |
| **Multi-Layout Engine** | Built-in `bsp`, `master`, `monocle`, and `fibonacci` layouts saved per workspace — plus custom Lua layouts with automatic Unicode T-junction divider inference. |
| **Modern Terminal Protocols** | Native Kitty keyboard protocol handling, OSC 52 clipboard passthrough, mouse forwarding &amp; divider drag, and DEC Mode `2048` in-band resize for instant Neovim 0.13 redraws. |
| **Full Lua UI &amp; Plugin System** | Customize every piece of the UI in Lua: top/bottom/hidden 3-slot modular bar (`left`/`center`/`right`), clickable multi-span modules (`on_click`), divider styles (`thin`/`heavy`/`double`/`dashed`/`none`), modal alignment &amp; rounded/sharp borders, outer gaps, floating overlay widgets, custom layouts, commands, and hooks. |
| **Crash-Safe Atomic Persistence** | Event-driven atomic temp-file + `rename` JSON snapshots with `/proc` foreground inspection so sessions survive restarts with zero setup. |
| **Linear Resource Safety** | Every PTY is tracked as a `linear` value in Blood's type system — closing panes reap asynchronously with zero leaked file descriptors or zombie shells. |
| **Measured Footprint** | **2.63 MB** native binary · **1** shared library (`libc.so.6`) · **3.8 ms** cold start to live prompt · **4.89 MB** idle RSS (1 pane) · **17.2 ms** for 50k VT lines (`AMD Ryzen 7 5700X`, `120×35` PTY). |

---

## Keybindings

No prefixes, no modal command line, no keybind config boilerplate:

| Key / Action | Effect |
|---|---|
| `Alt + Enter` | Auto-split focused pane (`V → H → V → H` binary spiral) |
| `Alt + q` | Close focused pane (or popup); removes empty workspace, exits on last pane |
| `Alt + m` | Save all sessions &amp; quit `bspmux` cleanly |
| `Alt + h / j / k / l` | Move focus left / down / up / right |
| `Alt + Shift + h / j / k / l` | Swap focused pane with neighbor |
| `Alt + Ctrl + h / j / k / l` | Resize nearest split ratio |
| `Alt + f` | Zoom / unzoom focused pane |
| `Alt + w` | Cycle workspace layout (`bsp → master → monocle → fibonacci → Lua layouts`) |
| `Alt + 1..9` | Switch to workspace `1..9` (created on demand if empty) |
| `Alt + Shift + 1..9` | Move focused pane to workspace `1..9` |
| `Alt + Space` | Open **Command Palette** (fuzzy search across everything) |
| `Alt + s` | Open **Session Switcher** (`Ctrl+n` new, `Ctrl+r` rename, `Ctrl+d` delete) |
| `Alt + r` | Rename current workspace (leave blank for dynamic active process name) |
| `Alt + d` | Set / edit / clear **workspace root directory** |
| `Alt + PgUp / PgDn` | Scroll pane scrollback history |
| Mouse click | Focus pane (or switch workspace / open sessions on the status bar) |
| Mouse drag on divider | Resize split ratio in real time |
| Mouse wheel | Scroll pane history (or forward directly to Neovim when mouse tracking is on) |

---

## Workspaces &amp; Sessions

```sh
bspmux              # Resume last active session right in the directories you left off
bspmux work         # Open or create a named session
bspmux list         # List saved sessions (* marks active)
```

- **Auto-numbered sessions (`0`, `1`, `2`, ...):** rename any session cleanly from `Alt+s` (`Ctrl+r`) or `Alt+Space`.
- **Workspace root resolution:** when spawning a new pane (`Alt+Enter` or a Lua bind), `bspmux` resolves the directory in order:
  1. Explicit `cwd` option on a Lua bind (if set)
  2. Current **workspace root** (`Alt+d`, displayed in the status bar)
  3. Focused pane's live `/proc/<PID>/cwd` — never stuck in the folder where `bspmux` was originally launched.
- **State files:** stored atomically under `~/.local/share/bspmux/` (`state.json` and `sessions/<name>.json`).

---

## Lua Config &amp; Plugin API

Works with **zero configuration** out of the box — and when you want full extensibility, `bspmux` embeds a Lua 5.1 VM (`pkg/lua`, zero external shared libraries) with automatic discovery and live hot-reload (`Alt+Space` → `Reload init.lua & plugins`):

- `~/.config/bspmux/init.lua` — themes, options &amp; keybinds
- `~/.config/bspmux/plugins/*.lua` — auto-loaded in sorted order, **no plugin manager required**

> **Full reference &amp; examples:** read [**`docs/lua-api.md`**](docs/lua-api.md) for every theme key, bar module, UI option, event hook, context field, and imperative action.

![bspmux real live Lua UI customization capture](docs/ui-showcase.gif)

<sub>Real live capture of <code>bspmux</code> hot-reloading <code>init.lua</code> across 6 UI states: zero-config BSP → top 3-slot bar with clickable Lua pills &amp; heavy dividers → 5-pane golden-ratio Fibonacci spiral with double dividers &amp; floating corner HUD → top-aligned rounded Command Palette → rounded floating popup → minimal barless dashed-divider mode with outer gaps.</sub>

### Customization Example (`~/.config/bspmux/init.lua`)

```lua
-- 1. Custom theme ("#RRGGBB" or "transparent" to inherit terminal opacity/blur)
bspmux.theme({
  accent         = "#cba6f7", -- active divider, active workspace & palette highlight
  border_dim     = "#45475a",
  bar_bg         = "transparent",
  bar_active_fg  = "#cdd6f4",
  session_bg     = "#313244",
  session_fg     = "#cba6f7",
  root_fg        = "#89dceb",
  modal_bg       = "#1e1e2e",
  modal_foot_bg  = "#181825",
  modal_input_bg = "#313244",
  modal_sel_bg   = "#45475a",
})

-- 2. Full UI styling (dividers, modal alignment/borders, popup borders, outer gaps)
bspmux.ui({
  dividers     = "heavy",   -- "thin" | "heavy" | "double" | "dashed" | "none"
  modal_align  = "center",  -- "center" | "top" | "bottom"
  modal_border = "rounded", -- "none" | "rounded" | "sharp"
  popup_border = "rounded",
})

-- 3. Modular 3-slot bar (top/bottom/none) with clickable custom Lua modules
bspmux.module("layout_pill", {
  render = function(ctx)
    return {
      { text = " " .. ctx.layout .. " ", fg = "#1e1e2e", bg = "#cba6f7", bold = true },
      { text = " " .. ctx.pane_count .. "p ", fg = "#cdd6f4", bg = "#313244" },
    }
  end,
  on_click = function() bspmux.cycle_layout() end,
})

bspmux.bar({
  position  = "bottom", -- "bottom" | "top" | "none"
  separator = "  ",
  left      = { "session", "layout_pill", "toast" },
  center    = { "workspaces" },
  right     = { "root", "clock" },
})

-- 4. Behavior options, scratchpad popups & Lua callback binds
bspmux.options({
  shell        = "/usr/bin/fish",
  layout       = "bsp",  -- "bsp", "master", "monocle", "fibonacci", or any Lua layout
  master_ratio = 580,
  split_step   = 60,
  popup_width  = 86,
  popup_height = 84,
})

bspmux.bind("alt+g", "lazygit", { mode = "popup", label = "Lazygit" })
bspmux.bind("alt+b", "btop",    { mode = "popup", label = "System Monitor" })
bspmux.bind("alt+n", "nvim")

bspmux.bind("alt+x", function(ctx)
  bspmux.send_keys("clear && git status -sb\r")
  bspmux.toast("git status · " .. ctx.cwd)
end, { label = "Quick Git Status" })

-- 5. Custom Command Palette workflow (Alt+Space -> "Dev Layout")
bspmux.command("Dev Layout (Editor + Tests)", function(ctx)
  bspmux.set_layout("master")
  bspmux.split("blood test", { stay = true })
  bspmux.toast("dev workspace ready in " .. ctx.cwd)
end, { category = "Workflows", detail = "master + test runner" })
```

See [`examples/plugins/rice-bar.lua`](examples/plugins/rice-bar.lua) for a full top-bar + clickable buttons + floating corner HUD example.

### Example Plugins: Custom Tiling Layouts (`examples/plugins/`)

Drop any plugin file into `~/.config/bspmux/plugins/` to add its layout to `Alt+w` and `Alt+Space` — connected Unicode dividers (`│ ─ ├ ┤ ┬ ┴ ┼`) and focus highlights are inferred automatically:

- [`examples/plugins/dwm.lua`](examples/plugins/dwm.lua) — `dwm` Master + Stack
- [`examples/plugins/fibonacci.lua`](examples/plugins/fibonacci.lua) — clockwise golden-ratio (`0.618`) Fibonacci spiral
- [`examples/plugins/monocle.lua`](examples/plugins/monocle.lua) — full-screen single-pane Monocle
- [`examples/plugins/centered.lua`](examples/plugins/centered.lua) — 3-column Centered Master for ultrawide monitors

```text
  dwm (master + stack)        fibonacci (golden 0.618)         monocle
┌──────────────┬────────┐   ┌──────────────┬───────────┐   ┌───────────────────────┐
│              │   2    │   │              │     2     │   │                       │
│      1       ├────────┤   │      1       ├────┬──────┤   │    focused pane       │
│   (master)   │   3    │   │   (61.8%)    │ 5  │  3   │   │     (100% area)       │
│              │        │   │              ├───┬┘      │   │                       │
└──────────────┴────────┘   └──────────────┴─4─┴───────┘   └───────────────────────┘
```

```lua
-- dwm-style Master + Stack in Lua (selectable via Alt+w and Alt+Space)
bspmux.layout("dwm", function(panes, area, opts)
  local n = #panes
  if n == 1 then
    return { { id = panes[1].id, x = area.x, y = area.y, w = area.w, h = area.h } }
  end
  local mw = math.floor((area.w - 1) * opts.master_ratio / 1000)
  local sx, sw = area.x + mw + 1, area.w - mw - 1
  local rects = { { id = panes[1].id, x = area.x, y = area.y, w = mw, h = area.h } }
  local stack_n = n - 1
  local base_h = math.floor((area.h - (stack_n - 1)) / stack_n)
  local cy = area.y
  for i = 2, n do
    local h = (i == n) and (area.y + area.h - cy) or base_h
    rects[#rects + 1] = { id = panes[i].id, x = sx, y = cy, w = sw, h = h }
    cy = cy + h + 1
  end
  return rects
end)
```

See [**`docs/lua-api.md`**](docs/lua-api.md) for the complete Lua API documentation (`theme`, `options`, `bind`, `layout`, `command`, `status`, `on`, `ctx`, and all imperative actions).

---

## Install

### Prerequisites

- **Linux x86-64** (glibc 2.27+, Clang 16+)
- **[Blood](https://github.com/anomalyco/blood) `0.0.25+`**:

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
export PATH="$HOME/.blood/bin:$PATH"
```

### Build &amp; Install

```sh
git clone https://github.com/hakenshi/bspmux
cd bspmux
blood test
blood build bspmux.main -o ~/.local/bin/bspmux
```

---

## Architecture

Built entirely in Blood using first-party packages (`pty`, `vt`, `terminal`, `lua`, `time`, `fuzzy`) — zero external C frameworks, zero daemon complexity, and compile-time linear resource safety:

```text
bspmux/
├── main.blood             # Entry point, CLI, epoll multiplexing & SIGWINCH handling
├── package.blood          # Blood manifest & explicit capability grants
├── src/
│   ├── bsp.blood          # Multi-layout engine (BSP, master, monocle, fibonacci & divider inference)
│   ├── pane.blood         # Linear PTY + VT500 emulator, key/mouse/OSC 52/Mode 2048 routing
│   ├── proc.blood         # Linux /proc/<pid> foreground tpgid, cwd, comm & cmdline reader
│   ├── session.blood      # Atomic JSON session/workspace persistence & auto-restore
│   ├── config.blood       # Embedded Lua VM (pkg/lua) for init.lua, plugins/*.lua, themes & hooks
│   ├── palette.blood      # Fuzzy Command Palette, Session Switcher & inline prompts
│   ├── render.blood       # Diff-encoded TUI compositor, green active junctions & status bar
│   ├── app.blood          # Multi-session state machine & non-blocking pane teardown
│   └── *_tests.blood      # Unit tests for BSP, /proc, MemFs persistence, Lua & renderer
├── examples/
│   └── plugins/
│       ├── rice-bar.lua   # Full UI example: top 3-slot bar, clickable pills, heavy dividers & HUD
│       ├── dwm.lua        # Example Lua plugin: dwm Master + Stack layout
│       ├── fibonacci.lua  # Example Lua plugin: clockwise golden-ratio Fibonacci spiral
│       ├── monocle.lua    # Example Lua plugin: full-screen Monocle layout
│       └── centered.lua   # Example Lua plugin: 3-column Centered Master layout
└── docs/
    ├── lua-api.md             # Complete Lua configuration & plugin API guide
    ├── demo.gif               # Real live PTY recording of bspmux
    ├── ui-showcase.gif        # Real live capture: Lua UI, top bar, modules, Fibonacci & barless mode
    ├── screenshot-tiling.png  # Real capture: BSP layout & status bar
    ├── screenshot-palette.png # Real capture: fuzzy Command Palette (`Alt+Space`)
    ├── screenshot-root.png    # Real capture: workspace root prompt (`Alt+d`)
    └── screenshot-popup.png   # Real capture: Lua floating scratchpad popup
```

---

## License

MIT
