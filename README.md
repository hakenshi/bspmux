<div align="center">

# bspmux

**A lean, zero-leader-key, BSP tiling terminal multiplexer written in [Blood](https://github.com/anomalyco/blood).**

[![Built with Blood](https://img.shields.io/badge/built%20with-Blood%200.0.25-50dc78?style=flat-square&logoColor=white)](https://github.com/anomalyco/blood)
[![Binary Size](https://img.shields.io/badge/binary-2.6%20MB%20native-74c2d6?style=flat-square)](#install)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-1e222d?style=flat-square)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-828ca2?style=flat-square)](LICENSE)

[Features](#features) · [bspmux vs tmux](#bspmux-vs-tmux) · [Keybindings](#keybindings) · [Workspaces & Sessions](#workspaces--sessions) · [Lua Binds](#lua-binds) · [Install](#install)

<br>

![bspmux real terminal demo](docs/demo.gif)

<sub>Real live capture of <code>bspmux</code> running Neovim, Fish, <code>blood test</code>, BSP splits, workspace root, Command Palette, and Lua popup binds.</sub>

</div>

---

## Why bspmux

`tmux` accumulated three decades of complexity — a built-in text editor (copy mode), a bespoke scripting/format language, plugin managers (`tpm`, `tmux-resurrect`, `tmux-continuum`), and awkward `Ctrl-b` prefix chords (`Ctrl-b :rename-session`) that break flow.

**`bspmux`** cuts all of that out and behaves like a **binary space partitioning tiling window manager inside your terminal** — compiled to a **2.6 MB** native binary linking only `libc.so.6`, with compile-time linear PTY ownership (zero leaked descriptors or child processes).

---

## Features

### 1. Alternating BSP Auto-Tiling &amp; Spartan Status Bar

Press `Alt+Enter` and `bspmux` automatically slices your terminal in a clean alternating binary spiral (**Vertical → Horizontal → Vertical → Horizontal**). Thin 1-character Unicode dividers (`│`, `─`, `├`, `┤`, `┬`, `┴`, `┼`) highlight in emerald green strictly along the borders touching the focused pane, paired with a transparent 1-line bottom status bar.

![BSP Auto-Tiling and Status Bar](docs/screenshot-tiling.png)

---

### 2. Fuzzy Command Palette &amp; Instant Session Switcher

Zero `:rename-session` command prompts. Press `Alt+Space` to open a centered borderless fuzzy Command Palette grouped by **Sessions**, **Workspaces**, **Pane**, **Binds**, and **System** — or press `Alt+s` to jump straight to the Session Switcher (`Ctrl+n` new, `Ctrl+r` rename, `Ctrl+d` delete). Open sessions stay live in memory for instant switching.

![Fuzzy Command Palette](docs/screenshot-palette.png)

---

### 3. Workspace Root &amp; Native `/proc` Session Revive

Tired of every new split opening in the directory where your multiplexer was originally launched? Press `Alt+d` to pin a **Workspace Root** per workspace (or leave it unset to inherit the focused pane's live `/proc/<PID>/cwd`). Every layout mutation writes atomically to `~/.local/share/bspmux/sessions/` — relaunch `bspmux` from anywhere and your workspaces, splits, working directories, and running foreground apps revive automatically.

![Workspace Root Prompt](docs/screenshot-root.png)

---

### 4. Embedded Lua Scratchpad Popups &amp; Command Binds

Works with zero configuration out of the box. Drop a 3-line `~/.config/bspmux/init.lua` (evaluated by Blood's built-in `pkg/lua` VM) to bind tools directly to splits or centered floating scratchpad popups that auto-close when the program exits.

![Lua Floating Scratchpad Popup](docs/screenshot-popup.png)

---

## `bspmux` vs `tmux`

### Native Features — Zero Plugins

![bspmux vs tmux native feature comparison rendered with Bloodshot](docs/vs-tmux.png)

### Trust me bro benchmarks

![bspmux vs tmux live terminal benchmark race rendered with Bloodshot](docs/benchmarks.gif)

<sub>Visuals rendered with <a href="https://github.com/anomalyco/bloodshot">Bloodshot</a>. Measured on AMD Ryzen 7 5700X · Arch Linux x86-64 · <code>tmux 3.8a</code> (<code>-f /dev/null</code>) · <code>bspmux 0.1.0</code> (<code>Blood 0.0.25</code>) inside isolated <code>120×35</code> PTYs (medians across repeated runs). Full transparency: <code>bspmux</code> pre-allocates scrollback pages per pane in <code>pkg/vt</code>, so at 4 split panes RSS sits around 16.8 MB vs tmux's 14.2 MB combined.</sub>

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

## Lua Binds

Works with **zero configuration** out of the box. When you want quick-launch binds for programs or scratchpad popups, create `~/.config/bspmux/init.lua`:

```lua
-- Floating centered scratchpad popups (auto-close when the program exits; press again to toggle)
bind("alt+g", "lazygit", { mode = "popup", label = "Lazygit" })
bind("alt+b", "btop", { mode = "popup", label = "System Monitor" })

-- Auto-split panes (auto-close on exit by default, or set `stay = true` to drop into $SHELL)
bind("alt+n", "nvim")
bind("alt+t", { "fish", "-i" }, { stay = true })

-- Optional: override default shell (defaults to $SHELL)
-- set_shell("/usr/bin/fish")
```

Every Lua bind also shows up inside the **Command Palette** (`Alt+Space`), and you can hot-reload `init.lua` live via `Alt+Space` → `Reload init.lua`.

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
│   ├── bsp.blood          # Pure BSP tree engine (splits, geometry, nav, swap, resize, drag)
│   ├── pane.blood         # Linear PTY + VT500 emulator, key/mouse/OSC 52/Mode 2048 routing
│   ├── proc.blood         # Linux /proc/<pid> foreground tpgid, cwd, comm & cmdline reader
│   ├── session.blood      # Atomic JSON session/workspace persistence & auto-restore
│   ├── config.blood       # Embedded Lua VM (pkg/lua) for custom bind() config
│   ├── palette.blood      # Fuzzy Command Palette, Session Switcher & inline prompts
│   ├── render.blood       # Diff-encoded TUI compositor, green active junctions & status bar
│   ├── app.blood          # Multi-session state machine & non-blocking pane teardown
│   └── *_tests.blood      # Unit tests for BSP, /proc, MemFs persistence, Lua & renderer
└── docs/
    ├── demo.gif               # Real live PTY recording of bspmux
    ├── screenshot-tiling.png  # Real capture: BSP layout & status bar
    ├── screenshot-palette.png # Real capture: fuzzy Command Palette (`Alt+Space`)
    ├── screenshot-root.png    # Real capture: workspace root prompt (`Alt+d`)
    ├── screenshot-popup.png   # Real capture: Lua floating scratchpad popup
    ├── vs-tmux.png            # Native feature comparison rendered with Bloodshot
    └── benchmarks.gif         # Side-by-side benchmark race rendered with Bloodshot
```

---

## License

MIT
