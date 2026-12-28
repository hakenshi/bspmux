<div align="center">

# bspmux

**A tiling terminal multiplexer written in [Blood](https://github.com/anomalyco/blood).**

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

## Use bspmux if:

- You don't want to configure your terminal multiplexer.
- You want a tool with good defaults out of the box.
- You think that the other options around kinda don't really resonate with you.
- You want something new and fresh minded with ui/ux in mind.
- You like things that do one thing and do it well.
- You don't like bloated software.
- You think that prefix keys are weird.

## Why this thing even exists?

Because i find tmux or zellij bloated and i don't really like them. Don't get me wrong, they are both incredible pieces of software, also, kudos for the developers that made these tools possible in the first place, but, i still think that tmux is a bit old, bloated and it cames from a different time. Many of its features follow a philosophy that i don't agree, specially the idea that "the software should be naked, if you want some kind of ergonomics you have to configured it yourself either with a file or with plugins" and i find this a bit annoying from time to time.
That's why i incorporated the things i like from window managers i like and used in the past (Hyprland and BSPWM) into this project, because, that's kinda how i see terminal multiplexers.
They turn your terminal into a sort off window manager, and tmux is like i3 to me and it doenst really have automatic window partitioning, i have to do it by hand. With a prefix.

And i don't like this.

---

## Features

### 1. Multi-Layout Auto-Tiling

Press `Alt+Enter` to split automatically and `Alt+w` (or `Alt+Space` → **Layouts**) to switch layouts per workspace on the fly:

Included by default:
- **`bsp`** — alternating binary spiral with per-split ratios. See dwindle.

Included via plugins:
- **`master`** — dwm-style Master + Stack with adjustable master ratio
- **`monocle`** — focused pane fills 100% of the screen
- **`fibonacci`** — clockwise golden-ratio spiral layout
- **`custom`** - this thing is hackeable, because, every tool in the linux ecosystem needs to be hackeable for some reason. So, since i don't use any of these layouts above, i made them into plugins that you can install by just copying the code into your own configuration.

![BSP Auto-Tiling and Status Bar](docs/screenshot-tiling.png)

---

### 2. Fuzzy Command Palette

Press `Alt+Space` to open a centered borderless fuzzy Command Palette grouped by **Sessions**, **Workspaces**, **Pane**, **Binds**, **Plugins**, and **System**

## 3. Instant Session Switcher

or press `Alt+s` to jump straight to the Session Switcher (`Ctrl+n` new, `Ctrl+r` rename, `Ctrl+d` delete). Open sessions stay live in memory for instant switching.

![Fuzzy Command Palette](docs/screenshot-palette.png)

---

### 3. Workspace Root

Press `Alt+d` to pin a **Workspace Root** per workspace or leave it unset to inherit the focused pane's live current working directory automatically.

![Workspace Root Prompt](docs/screenshot-root.png)

## 4. Native Session Restore

Every layout mutation writes atomically to `~/.local/share/bspmux/sessions/`, so relaunching `bspmux` from anywhere restores your workspaces, splits, working directories, and running foreground applications automatically.

---

### 4. Embedded Lua Config, Plugins &amp; Scratchpad Popups

Works with zero configuration out of the box. If you want custom themes, behavior options, Command Palette actions, reactive status bar widgets, lifecycle hooks, or floating scratchpad popups, drop `~/.config/bspmux/init.lua` and any files into `~/.config/bspmux/plugins/*.lua`.

![Lua Floating Scratchpad Popup](docs/screenshot-popup.png)

---

## Highlights

| Capability | Details |
|---|---|
| Direct `Alt+*` bindings for splits, layout cycling (`Alt+w`), focus, swap, resize, zoom, workspaces, palette, and session switching. |
| **Modern Terminal Protocols** | Native Kitty keyboard protocol handling, OSC 52 clipboard passthrough, mouse forwarding &amp; divider drag, and DEC Mode `2048` in-band resize for instant Neovim 0.13 redraws. |
| **Full Lua UI &amp; Plugin System** | Customize every piece of the UI in Lua: top/bottom/hidden 3-slot modular bar (`left`/`center`/`right`), clickable multi-span modules (`on_click`), divider styles (`thin`/`heavy`/`double`/`dashed`/`none`), modal alignment &amp; rounded/sharp borders, outer gaps, floating overlay widgets, custom layouts, commands, and hooks. |
| **Linear Resource Safety** | Every PTY is tracked as a `linear` value in Blood's type system, closing panes reap asynchronously with zero leaked file descriptors or zombie shells. |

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
| `Alt + w` | Cycle workspace layout |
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
See [**`docs/lua-api.md`**](docs/lua-api.md) for the complete Lua API documentation (`theme`, `options`, `bind`, `layout`, `command`, `status`, `on`, `ctx`, and all imperative actions).

---

## Install

Single **2.7 MB** native Linux x86-64 binary linking only `libc.so.6` — **no Blood toolchain required** to run it.

### Quick Install (recommended)

```sh
curl -fsSL https://raw.githubusercontent.com/hakenshi/bspmux/main/install.sh | sh
```

Verifies SHA-256 and installs `bspmux` into `~/.local/bin/bspmux` (override with `INSTALL_DIR=...`).

### Direct Binary Download

Grab `bspmux` (or `bspmux-linux-x86_64.tar.gz` + `SHA256SUMS.txt`) from [GitHub Releases](https://github.com/hakenshi/bspmux/releases/latest), drop it in your `PATH`, and run:

```sh
curl -fsSL https://github.com/hakenshi/bspmux/releases/latest/download/bspmux -o ~/.local/bin/bspmux
chmod +x ~/.local/bin/bspmux
bspmux
```

### Build from Source

Requires **Linux x86-64** (glibc 2.27+, Clang 16+) and **[Blood](https://github.com/anomalyco/blood) `0.0.25+`**:

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
export PATH="$HOME/.blood/bin:$PATH"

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
│   ├── config/
│   │   ├── types.blood    # Config, Theme, BarConfig, UiConfig & key/color parsers
│   │   ├── prelude.blood  # Embedded Lua API prelude (`bspmux.*`)
│   │   ├── decode.blood   # Lua table decoders & config/plugin loader
│   │   └── runtime.blood  # Live Lua VM runtime (callbacks, events, layouts, modules)
│   ├── palette.blood      # Fuzzy Command Palette, Session Switcher & inline prompts
│   ├── render/
│   │   ├── pane.blood     # VT cell blitting, selection highlight, dimming & dividers
│   │   ├── bar.blood      # Modular 3-slot status bar, clickable pills & widgets
│   │   └── modals.blood   # Centered Command Palette, prompts & floating popups
│   ├── app/
│   │   ├── state.blood    # Core App/Session/Workspace state & pane lifecycle
│   │   ├── layouts.blood  # Layout switching, splitting, focus, zoom & popups
│   │   ├── plugins.blood  # Hot-reload, status refresh, Lua actions & event hooks
│   │   ├── sessions.blood # Persistence, restore, switching, rename/delete & reap
│   │   ├── palette.blood  # Palette item builder, actions & inline prompts
│   │   ├── input.blood    # Keyboard, overlay & mouse event routing
│   │   └── render.blood   # Top-level compositor pass & graceful shutdown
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
