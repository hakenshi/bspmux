<div align="center">

# bspmux

**A lean, zero-leader-key, BSP tiling terminal multiplexer written in [Blood](https://github.com/anomalyco/blood).**

[![Built with Blood](https://img.shields.io/badge/built%20with-Blood%200.0.25-50dc78?style=flat-square&logoColor=white)](https://github.com/anomalyco/blood)
[![Binary Size](https://img.shields.io/badge/binary-2.7%20MB%20native-74c2d6?style=flat-square)](#install)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-1e222d?style=flat-square)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-828ca2?style=flat-square)](LICENSE)

[Features](#features) · [vs tmux &amp; Zellij](#bspmux-vs-tmux--zellij) · [Keybindings](#keybindings) · [Workspaces &amp; Sessions](#workspaces--sessions) · [Lua Plugin API](#lua-config--plugin-api) · [Install](#install)

<br>

![bspmux real terminal demo](docs/demo.gif)

<sub>Real live capture of <code>bspmux</code> running Neovim, Fish, <code>blood test</code>, BSP splits, workspace root, Command Palette, and Lua popup binds.</sub>

</div>

---

## Why bspmux

`tmux` accumulated three decades of complexity — a built-in text editor (copy mode), a bespoke scripting/format language, plugin managers (`tpm`, `tmux-resurrect`, `tmux-continuum`), and awkward `Ctrl-b` prefix chords (`Ctrl-b :rename-session`) that break flow.

**`bspmux`** cuts all of that out and behaves like a **binary space partitioning tiling window manager inside your terminal** — compiled to a **2.7 MB** native binary linking only `libc.so.6`, with compile-time linear PTY ownership (zero leaked descriptors or child processes) and a built-in Lua plugin runtime.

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

### 4. Embedded Lua Config &amp; Plugin API

Works with zero configuration out of the box. When you want to customize themes, tweak options, register Command Palette actions, add dynamic status bar widgets, hook lifecycle events, or bind floating scratchpad popups, drop `~/.config/bspmux/init.lua` and any files into `~/.config/bspmux/plugins/*.lua` — evaluated by Blood's built-in `pkg/lua` VM with zero plugin managers and live hot-reload.

![Lua Floating Scratchpad Popup](docs/screenshot-popup.png)

---

## `bspmux` vs `tmux` &amp; `Zellij`

### Native Features — Zero Plugins

![bspmux vs tmux vs Zellij native feature comparison rendered with Bloodshot](docs/vs-tmux.png)

### Trust me bro benchmarks

![bspmux vs tmux vs Zellij live terminal benchmark race rendered with Bloodshot](docs/benchmarks.gif)

<sub>Visuals rendered with <a href="https://github.com/anomalyco/bloodshot">Bloodshot</a>. Measured on AMD Ryzen 7 5700X · Arch Linux x86-64 · <code>bspmux 0.1.0</code> (<code>Blood 0.0.25</code>) · <code>tmux 3.8a</code> (<code>-f /dev/null</code>) · <code>zellij 0.46.2</code> (clean KDL config, tips disabled) inside isolated <code>120×35</code> PTYs (medians across repeated runs, startup timed to live <code>/bin/sh</code> prompt, RSS includes client + server). Full transparency: <code>bspmux</code> pre-allocates scrollback pages per pane in <code>pkg/vt</code>, so at 4 split panes RSS sits around 16.8 MB vs tmux's 14.2 MB combined (still ~4.5x leaner than a single idle Zellij pane).</sub>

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

## Lua Config &amp; Plugin API

Works with **zero configuration** out of the box — and when you want full extensibility, `bspmux` ships an embedded Lua VM (`pkg/lua`, zero external shared libraries) with **automatic plugin discovery**:

- `~/.config/bspmux/init.lua` — your personal config
- `~/.config/bspmux/plugins/*.lua` — auto-loaded in sorted order, **no plugin manager required**
- **Hot reload live:** `Alt+Space` → `Reload init.lua & plugins` (or call `bspmux.reload()`)

### Example `~/.config/bspmux/init.lua`

```lua
-- Customize colors ("#RRGGBB" or "transparent")
bspmux.theme({
  accent     = "#50dc78", -- active divider, active workspace number & palette highlight
  bar_bg     = "transparent",
  session_bg = "#223e2e",
  session_fg = "#70ee94",
  root_fg    = "#74c2d6",
})

-- Tune behavior & UI options
bspmux.options({
  shell        = "/usr/bin/fish",
  split_step   = 60,     -- resize step (out of 1000)
  status_bar   = true,
  status_clock = true,
  status_host  = true,
  auto_revive  = true,   -- restore running foreground commands on startup
  popup_width  = 82,     -- floating popup % of terminal width
  popup_height = 80,     -- floating popup % of terminal height
})

-- Floating scratchpad popups & command binds (top-level `bind` / `set_shell` aliases also work)
bspmux.bind("alt+g", "lazygit", { mode = "popup", label = "Lazygit" })
bspmux.bind("alt+b", "btop",    { mode = "popup", label = "System Monitor" })
bspmux.bind("alt+n", "nvim")
bspmux.bind("alt+t", { "fish", "-i" }, { stay = true })
```

### Example Plugin (`~/.config/bspmux/plugins/dev.lua`)

```lua
-- Dynamic status bar widget (runs with live `ctx`, returns string or { text, color })
bspmux.status(function(ctx)
  return { text = ctx.pane_count .. " panes", color = "#74c2d6" }
end)

-- Register custom Command Palette entries (Alt+Space)
bspmux.command("Run Tests in Split", function(ctx)
  bspmux.split("blood test", { stay = true })
  bspmux.toast("Running tests in " .. ctx.cwd)
end, { category = "Dev", detail = "auto-split", shortcut = "Alt+T" })

-- Lua callback keybinds (script any sequence of multiplexer actions)
bspmux.bind("alt+x", function(ctx)
  bspmux.send_keys("clear && git status\r")
end, { label = "Quick Git Status" })

-- Lifecycle hooks
bspmux.on("pane_split", function(ctx)
  bspmux.toast("Split #" .. ctx.pane_count .. " on ws " .. ctx.workspace)
end)
```

### API Reference

| API | Description |
|---|---|
| `bspmux.theme(tbl)` | Override palette (`accent`/`border_active`, `border_dim`, `bar_bg`, `bar_fg`, `bar_dim`, `bar_active_fg`, `session_bg`, `session_fg`, `root_fg`, `warn_fg`, `modal_bg`, `modal_foot_bg`, `modal_input_bg`, `modal_sel_bg`, `modal_fg`, `modal_muted`, `modal_faint`) |
| `bspmux.options(tbl)` | Configure `shell`, `split_step`, `save_debounce_ms`, `status_bar`, `status_clock`, `status_host`, `auto_revive`, `popup_width`, `popup_height` |
| `bspmux.bind(combo, cmd_or_fn, opts?)` | Bind a key combo (`"alt+g"`, `"alt+shift+t"`, ...) to a command string/argv or Lua callback `function(ctx)` (`opts`: `mode = "split"\|"popup"`, `stay`, `cwd`, `label`) |
| `bspmux.command(title, cmd_or_fn, opts?)` | Add a fuzzy-searchable entry to the Command Palette (`opts`: `category`, `detail`, `shortcut`, `mode`, `stay`, `cwd`) |
| `bspmux.status(fn_or_str)` | Append a reactive status bar segment returning `"text"` or `{ text = "...", color = "#RRGGBB" }` |
| `bspmux.on(event, fn)` | Hook lifecycle events: `startup`, `pane_split`, `pane_close`, `workspace_switch`, `workspace_root_change`, `session_switch`, `config_reload` |
| Imperative actions | Inside any callback or hook: `bspmux.toast(msg)`, `split(cmd, opts?)`, `popup(cmd, opts?)`, `close_pane()`, `zoom()`, `switch_workspace(n)`, `switch_session(name)`, `new_session()`, `set_root(path)`, `clear_root()`, `rename_workspace(name)`, `rename_session(name)`, `send_keys(text)`, `reload()`, `quit()` |
| `ctx` table | Passed to every callback, hook, and status widget: `session`, `workspace`, `workspace_name`, `workspace_root`, `cwd`, `pane_count`, `cols`, `rows` |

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
│   ├── config.blood       # Embedded Lua VM (pkg/lua) for init.lua, plugins/*.lua, themes & hooks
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
    ├── vs-tmux.png            # 3-way feature comparison (bspmux vs tmux vs Zellij) rendered with Bloodshot
    └── benchmarks.gif         # 3-way benchmark race (bspmux vs tmux vs Zellij) rendered with Bloodshot
```

---

## License

MIT
