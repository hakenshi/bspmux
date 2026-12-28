<div align="center">

# bspmux

**A tiling terminal multiplexer written in [Blood](https://github.com/anomalyco/blood).**

[![Built with Blood](https://img.shields.io/badge/built%20with-Blood%200.0.25-50dc78?style=flat-square&logoColor=white)](https://github.com/anomalyco/blood)
[![Binary Size](https://img.shields.io/badge/binary-2.7%20MB%20native-74c2d6?style=flat-square)](#install)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-1e222d?style=flat-square)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-828ca2?style=flat-square)](LICENSE)

[Features](#features) · [Keybindings](#keybindings) · [Workspaces &amp; Sessions](#workspaces--sessions) · [Lua](#lua) · [Install](#install)

<br>

![bspmux real terminal demo](docs/demo.gif)

<sub>Neovim, Fish, <code>blood test</code>, BSP splits, workspace root, Command Palette, and Lua popup binds running in <code>bspmux</code>.</sub>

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

## Why does this even exist?

Because I find tmux and zellij bloated and I don't really like using them. Don't get me wrong, they are both great pieces of software, and kudos to the developers who built them. I just think tmux comes from a different time and follows a philosophy I don't really agree with — the idea that the tool should start naked and if you want basic ergonomics you have to go hunt down configs and plugins.

So I took the parts I like from tiling window managers I've used (Hyprland and BSPWM) and turned them into a terminal multiplexer. To me, tmux feels like i3: there's no automatic window partitioning, I have to split everything by hand, with a prefix.

And I don't like that.

---

## Features

### 1. Auto-Tiling (and other layouts)

Hit `Alt+Enter` and it just splits for you (`V → H → V → H`). If you want something else, hit `Alt+w` (or `Alt+Space` → **Layouts**) to switch per workspace:

- **`bsp`** — alternating binary spiral with per-split ratios (like dwindle). The default.
- **`master`** — dwm-style master + stack, resize with `Alt+Ctrl+h/l` or drag the divider.
- **`monocle`** — focused pane fills the screen.
- **`fibonacci`** — clockwise golden-ratio spiral.
- **Custom Lua layouts** — because every tool in the Linux ecosystem needs to be hackable for some reason. If you want a weird layout, write it in Lua and drop it in `~/.config/bspmux/plugins/`.

![BSP Auto-Tiling and Status Bar](docs/screenshot-tiling.png)

---

### 2. Command Palette &amp; Session Switcher

No memorizing weird command strings. Press `Alt+Space` for a centered fuzzy Command Palette grouped by **Sessions**, **Workspaces**, **Pane**, **Binds**, **Plugins**, and **System**.

Or press `Alt+s` to jump straight to the Session Switcher (`Ctrl+n` new, `Ctrl+r` rename, `Ctrl+d` delete). Open sessions stay alive in memory so switching is instant.

![Fuzzy Command Palette](docs/screenshot-palette.png)

---

### 3. Workspace Root

Press `Alt+d` to pin a root folder for a workspace. Leave it unset and new panes just inherit the live working directory of whatever pane you're focused on.

![Workspace Root Prompt](docs/screenshot-root.png)

---

### 4. Session Restore

Every layout change gets saved to `~/.local/share/bspmux/sessions/`. Run `bspmux` again and it brings back your workspaces, splits, directories, and whatever was running in them.

---

### 5. Lua Config, Plugins &amp; Popups

Works fine with zero config. If you *do* want to tweak it, there's an embedded Lua 5.1 VM (`pkg/lua`, no external libs) that loads `~/.config/bspmux/init.lua` and anything in `~/.config/bspmux/plugins/*.lua`.

You can change colors (including pywal), move or hide the status bar, build your own clickable bar modules, bind commands to floating popups, write hooks, or make custom layouts.

![Lua Floating Scratchpad Popup](docs/screenshot-popup.png)

---

## Keybindings

No leader key, no modes. Just `Alt`:

| Key / Action | What it does |
|---|---|
| `Alt + Enter` | Split focused pane automatically |
| `Alt + q` | Close focused pane (or popup). Removes empty workspace, quits on last pane |
| `Alt + m` | Save all sessions and quit |
| `Alt + h / j / k / l` | Move focus left / down / up / right |
| `Alt + Shift + h / j / k / l` | Swap focused pane with neighbor |
| `Alt + Ctrl + h / j / k / l` | Resize nearest split |
| `Alt + f` | Zoom / unzoom focused pane |
| `Alt + w` | Cycle workspace layout |
| `Alt + 1..9` | Switch to workspace `1..9` (creates it if empty) |
| `Alt + Shift + 1..9` | Move focused pane to workspace `1..9` |
| `Alt + Space` | Open Command Palette |
| `Alt + s` | Open Session Switcher (`Ctrl+n` new, `Ctrl+r` rename, `Ctrl+d` delete) |
| `Alt + r` | Rename workspace (blank = active process name) |
| `Alt + d` | Set / edit / clear workspace root directory |
| `Alt + PgUp / PgDn` | Scrollback up / down |
| Mouse click | Focus pane, switch workspace, or click status bar modules |
| Mouse drag | Drag divider to resize, or drag inside a pane to select &amp; copy (OSC 52) |
| Mouse wheel | Scroll history (or forward straight to apps like Neovim) |

---

## Workspaces &amp; Sessions

```sh
bspmux              # Resume last active session
bspmux work         # Open or create a session called "work"
bspmux list         # List saved sessions (* is active)
```

Sessions are auto-numbered (`0`, `1`, `2`, ...) until you rename them from `Alt+s` (`Ctrl+r`) or `Alt+Space`.

When you spawn a new pane, `bspmux` picks its directory in this order:
1. Explicit `cwd` from a Lua bind (if set)
2. The workspace root (`Alt+d`, shown in the bar)
3. The focused pane's live `/proc/<PID>/cwd` — so you don't end up back in whatever folder you originally launched `bspmux` from.

State lives in `~/.local/share/bspmux/` (`state.json` and `sessions/<name>.json`).

---

## Lua

Again: you don't need any of this to use `bspmux`. If you want to customize it anyway, edit `~/.config/bspmux/init.lua` and drop plugins into `~/.config/bspmux/plugins/*.lua`. Reload live with `Alt+Space` → `Reload init.lua & plugins`.

Full reference: [**`docs/lua-api.md`**](docs/lua-api.md).

![bspmux real live Lua UI customization capture](docs/ui-showcase.gif)

<sub>Hot-reloading <code>init.lua</code> across 6 setups: default BSP, top 3-slot bar with clickable Lua pills, 5-pane Fibonacci spiral with a corner HUD, top-aligned rounded Command Palette, rounded popup, and barless mode with outer gaps.</sub>

### Quick example (`~/.config/bspmux/init.lua`)

```lua
-- Colors ("#RRGGBB" or "transparent" to keep terminal opacity/blur)
bspmux.theme({
  accent         = "#cba6f7",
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

-- Dividers, modal alignment/borders, popup borders, outer gaps
bspmux.ui({
  dividers     = "heavy",   -- "thin" | "heavy" | "double" | "dashed" | "none"
  modal_align  = "center",  -- "center" | "top" | "bottom"
  modal_border = "rounded", -- "none" | "rounded" | "sharp"
  popup_border = "rounded",
})

-- Custom clickable status bar module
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

-- Behavior options & scrollback limit
bspmux.options({
  shell        = "/usr/bin/fish",
  layout       = "bsp",
  scrollback   = 2000,
  master_ratio = 580,
  split_step   = 60,
  popup_width  = 86,
  popup_height = 84,
})

-- Keybinds & floating popups
bspmux.bind("alt+g", "lazygit", { mode = "popup", label = "Lazygit" })
bspmux.bind("alt+b", "btop",    { mode = "popup", label = "System Monitor" })
bspmux.bind("alt+n", "nvim")

bspmux.bind("alt+x", function(ctx)
  bspmux.send_keys("clear && git status -sb\r")
  bspmux.toast("git status · " .. ctx.cwd)
end, { label = "Quick Git Status" })

-- Command Palette entry (Alt+Space -> "Dev Layout")
bspmux.command("Dev Layout (Editor + Tests)", function(ctx)
  bspmux.set_layout("master")
  bspmux.split("blood test", { stay = true })
  bspmux.toast("dev workspace ready in " .. ctx.cwd)
end, { category = "Workflows", detail = "master + test runner" })
```

### Example plugins (`examples/plugins/`)

Copy any of these into `~/.config/bspmux/plugins/` if you want them:

- [`rice-bar.lua`](examples/plugins/rice-bar.lua) — top 3-slot bar, clickable pills, heavy dividers, and floating corner HUD
- [`dwm.lua`](examples/plugins/dwm.lua) — dwm master + stack layout
- [`fibonacci.lua`](examples/plugins/fibonacci.lua) — clockwise golden-ratio Fibonacci spiral
- [`monocle.lua`](examples/plugins/monocle.lua) — full-screen monocle layout
- [`centered.lua`](examples/plugins/centered.lua) — 3-column centered master

For pywal, see [`examples/pywal/colors-bspmux.lua`](examples/pywal/colors-bspmux.lua).

---

## Install

It's a single **2.7 MB** Linux x86-64 binary linking only `libc.so.6`. You don't need Blood installed to run it.

```sh
curl -fsSL https://raw.githubusercontent.com/hakenshi/bspmux/main/install.sh | sh
```

That downloads the latest release, checks SHA-256, and puts it in `~/.local/bin/bspmux` (override with `INSTALL_DIR=...`).

Or grab it straight from [GitHub Releases](https://github.com/hakenshi/bspmux/releases/latest) and drop it in your `$PATH`:

```sh
curl -fsSL https://github.com/hakenshi/bspmux/releases/latest/download/bspmux -o ~/.local/bin/bspmux
chmod +x ~/.local/bin/bspmux
bspmux
```

### Build from source

Needs **Linux x86-64** (glibc 2.27+, Clang 16+) and **[Blood](https://github.com/anomalyco/blood) `0.0.25+`**:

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

Nothing fancy — just Blood with its first-party packages (`pty`, `vt`, `terminal`, `lua`, `time`, `fuzzy`) and no daemon:

```text
bspmux/
├── main.blood             # Entry point, CLI, epoll loop & SIGWINCH
├── package.blood          # Manifest & capability grants
├── src/
│   ├── bsp.blood          # Layouts (bsp, master, monocle, fibonacci & divider inference)
│   ├── pane.blood         # PTY + VT emulator, keys, mouse, OSC 52 & Mode 2048
│   ├── proc.blood         # Linux /proc/<pid> reader (tpgid, cwd, comm, cmdline)
│   ├── session.blood      # Atomic JSON session persistence & restore
│   ├── palette.blood      # Fuzzy Command Palette, Session Switcher & prompts
│   ├── config/
│   │   ├── types.blood    # Config, Theme, BarConfig, UiConfig & parsers
│   │   ├── prelude.blood  # Embedded Lua prelude (bspmux.*)
│   │   ├── decode.blood   # Lua table decoders & plugin loader
│   │   └── runtime.blood  # Live Lua VM runtime
│   ├── render/
│   │   ├── pane.blood     # Cell blitting, selection, dimming & dividers
│   │   ├── bar.blood      # 3-slot status bar, clickable modules & widgets
│   │   └── modals.blood   # Palette, prompts & popups
│   ├── app/
│   │   ├── state.blood    # App, Session, Workspace & pane lifecycle
│   │   ├── layouts.blood  # Layout switching, splitting, focus, zoom & popups
│   │   ├── plugins.blood  # Hot-reload, status refresh, Lua actions & hooks
│   │   ├── sessions.blood # Save, restore, switching, rename/delete & reap
│   │   ├── palette.blood  # Palette items, actions & prompt openers
│   │   ├── input.blood    # Keyboard, overlay & mouse routing
│   │   └── render.blood   # Compositor pass & shutdown
│   └── *_tests.blood      # Unit tests
├── examples/
│   ├── plugins/           # Example Lua layouts & bar configs
│   └── pywal/             # Pywal template
└── docs/                  # Lua API docs & real PTY screenshots/GIFs
```

---

## License

MIT
