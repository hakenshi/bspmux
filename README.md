<div align="center">

# bspmux

**A lean, zero-leader-key, BSP tiling terminal multiplexer written in [Blood](https://github.com/anomalyco/blood).**

[![Built with Blood](https://img.shields.io/badge/built%20with-Blood%200.0.25-50dc78?style=flat-square&logoColor=white)](https://github.com/anomalyco/blood)
[![Binary Size](https://img.shields.io/badge/binary-2.6%20MB%20native-74c2d6?style=flat-square)](#install)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-1e222d?style=flat-square)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-828ca2?style=flat-square)](LICENSE)

[Why bspmux](#why-bspmux) · [Benchmarks](#benchmarks) · [Keybindings](#keybindings) · [Workspaces & Sessions](#workspaces--sessions) · [Lua Binds](#hyprland-style-lua-binds) · [Install](#install) · [Architecture](#architecture)

<br>

![bspmux real terminal demo](docs/demo.gif)

<sub>Real live capture of <code>bspmux</code> running Neovim, Fish, <code>blood test</code>, BSP splits, workspace root, Command Palette, and Lua popup binds.</sub>

</div>

---

## Why bspmux

`tmux` accumulated three decades of complexity — a built-in text editor (copy mode), a bespoke scripting/format language, plugin managers (`tpm`, `tmux-resurrect`, `tmux-continuum`), and awkward `Ctrl-b` prefix chords (`Ctrl-b :rename-session`) that break flow.

**`bspmux`** throws all of that away and behaves like a **tiling window manager (`bspwm` / `Hyprland`) inside your terminal**:

- **Zero Leader Key.** Every navigation, split, resize, and workspace action is a direct `Alt` chord or mouse gesture.
- **Auto-Tiling BSP Tree.** Press `Alt+Enter` and the focused pane splits automatically along its longest visual axis (accounting for ~2:1 terminal cell aspect ratio).
- **100% Focused on Workspace & Session UX.**
  - **OpenCode-style Command Palette (`Alt+Space`):** fuzzy-search sessions, workspaces, pane actions, and custom Lua binds — no `:command-prompt` ever.
  - **Instant Session Switcher (`Alt+s`):** sessions default to `0..n` (renameable anytime), stay live in memory while `bspmux` runs, and restore automatically when you launch `bspmux` from anywhere.
  - **Workspace Root (`Alt+d`):** pin a root directory per workspace so new panes open where you actually work — or leave it unset to inherit the focused pane's live `/proc/<PID>/cwd`.
- **Native Event-Driven Atomic Persistence.** Every layout change writes atomically to `~/.local/share/bspmux/sessions/` (debounced 150 ms on resize), inspecting `/proc/<PID>/cwd` and `/proc/<PID>/cmdline` on Linux. No plugins required.
- **Neovim as a First-Class Citizen.** Full 24-bit truecolor, Kitty keyboard protocol, DEC Mode `2048` in-band resize (~1–6 ms redraws in Neovim 0.13), SGR mouse passthrough, bracketed paste, cursor shape sync (`DECSCUSR`), and OSC 52 clipboard passthrough.
- **Hyprland-style Lua Binds.** Optional `~/.config/bspmux/init.lua` powered by Blood's embedded `pkg/lua` VM to launch tools in splits or centered floating scratchpad popups (`lazygit`, `btop`, `nvim`).
- **Lean Single Binary.** Compiles to a **2.6 MB** native executable with compile-time linear PTY ownership (zero leaked descriptors/child processes).

---

## Screenshots

| BSP Auto-Tiling &amp; Status Bar | OpenCode-style Command Palette (`Alt+Space`) |
|---|---|
| ![bspmux 3-pane BSP tiling](docs/screenshot-tiling.png) | ![bspmux Command Palette](docs/screenshot-palette.png) |

---

## Benchmarks

Measured on **AMD Ryzen 7 5700X · Arch Linux x86-64 · `tmux 3.8a` (`-f /dev/null`) · `bspmux 0.1.0` (`Blood 0.0.25`)** inside isolated `120×35` PTYs (medians across repeated runs):

| Metric | `bspmux` | `tmux 3.8a` | Delta |
|---|---:|---:|---:|
| **Cold startup to first frame** | **1.7 ms** | 9.9 ms | **5.8× faster** |
| **Resident memory (1 pane, idle `/bin/sh`)** | **4.68 MB** | 13.79 MB *(client + server)* | **2.9× less RAM** |
| **50,000-line VT throughput (`seq 1 50000`)** | **16.6 ms** | 19.7 ms | **1.2× faster** |
| **Neovim 0.13 resize redraw (`SIGWINCH` / Mode 2048)** | **0.3 ms** | 0.5 ms | **1.7× faster** |
| **Runtime shared libraries (`ldd`)** | **1** (`libc.so.6`) | 9 (`libevent`, `ncursesw`, …) | **9× fewer** |
| **Auto-save, `/proc` revive, fuzzy palette, Lua binds** | **Built-in (0 plugins)** | External plugins (`tpm`, `resurrect`, …) | — |

<sub>Note: `bspmux` pre-allocates generous scrollback pages per pane in `pkg/vt`, so at 4 split panes RSS sits around 16.8 MB vs tmux's 14.2 MB combined.</sub>

---

## Keybindings

No prefixes, no modal command line, no keybind config boilerplate:

| Key / Action | Effect |
|---|---|
| `Alt + Enter` | Auto-split focused pane along longest visual axis |
| `Alt + q` | Close focused pane (or popup); removes empty workspace, exits on last pane |
| `Alt + m` | Save all sessions &amp; quit `bspmux` cleanly |
| `Alt + h / j / k / l` | Move focus left / down / up / right |
| `Alt + Shift + h / j / k / l` | Swap focused pane with neighbor |
| `Alt + Ctrl + h / j / k / l` | Resize nearest split ratio |
| `Alt + f` | Zoom / unzoom focused pane |
| `Alt + 1..9` | Switch to workspace `1..9` (creates it on demand like `bspwm`/`Hyprland`) |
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

## Workspaces & Sessions

```sh
bspmux              # Resume last active session right in the directories you left off
bspmux work         # Open or create a named session
bspmux list         # List saved sessions (* marks active)
```

- **Auto-numbered sessions (`0`, `1`, `2`, ...):** rename any session cleanly from `Alt+s` (`Ctrl+r`) or `Alt+Space`.
- **Workspace root resolution:** when spawning a new pane (`Alt+Enter` or a Lua bind), `bspmux` resolves the directory in order:
  1. Explicit `cwd` option on a Lua bind (if set)
  2. Current **workspace root** (`Alt+d`, displayed as `[~/projects/bspmux]` in the bar)
  3. Focused pane's live `/proc/<PID>/cwd` — never stuck in the folder where `bspmux` was originally launched.
- **State files:** stored atomically under `~/.local/share/bspmux/` (`state.json` and `sessions/<name>.json`).

---

## Hyprland-style Lua Binds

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

### Build & Install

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
│   ├── config.blood       # Embedded Lua VM (pkg/lua) for Hyprland-style bind() config
│   ├── palette.blood      # OpenCode-style Command Palette, Session Switcher & fuzzy ranker
│   ├── render.blood       # Diff-encoded TUI compositor, green active junctions & status bar
│   ├── app.blood          # Multi-session state machine & non-blocking pane teardown
│   └── *_tests.blood      # Unit tests for BSP, /proc, MemFs persistence, Lua & renderer
└── docs/
    ├── demo.gif               # Real live PTY recording of bspmux
    ├── screenshot-tiling.png  # Real capture: 3-pane BSP layout & status bar
    └── screenshot-palette.png # Real capture: fuzzy Command Palette (`Alt+Space`)
```

---

## License

MIT
