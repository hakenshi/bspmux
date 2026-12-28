# Benchmarks

Raw scripts, data, and charts rendered with Bloodshot 0.1.0.

## `bspmux` vs `tmux 3.8a` vs `zellij 0.46.2`

![bspmux vs tmux vs zellij](bspmux-vs-tmux-zellij.png)

All three ran in isolated temp dirs with the same shell (`/usr/bin/sh`), same terminal size (`120×36`), same `scrollback = 2000`, and no extra plugins.

| Metric | `bspmux` | `tmux 3.8a` | `zellij 0.46.2` |
|---|---|---|---|
| Cold start to prompt (median / p95) | **35.7 ms** (35.9) | 42.6 ms (47.8) | 301.3 ms (371.6) |
| Idle RSS (1 pane) | **5.09 MB** (1 proc) | 13.51 MB (client + server) | 19.86 MB (1 proc) |
| 500k-line flood (`seq 1 500000`, median of 3) | **0.150 s** (peak 7.25 MB) | 0.293 s (peak 13.92 MB) | 0.156 s (peak 19.93 MB) |
| Keystroke-to-screen latency (median / p95) | 0.18 ms (0.21) | **0.11 ms** (0.14) | 0.35 ms (0.61) |
| Resize storm (20×) | **389.0 ms** | 404.1 ms | 404.9 ms |
| Binary size | 2.8 MB (2 libs) | **1.4 MB** (9 libs) | 81 MB (static) |

Notes:
- `tmux` RSS sums unique PIDs (client + server), no double counting.
- Zellij's first-run welcome modal is dismissed before timing startup.
- Reproduce with `python3 benchmarks/bench_compare.py`. Raw output: [`bench_compare.json`](bench_compare.json).

## 30-minute 12-pane soak test

![bspmux 30-minute 12-pane soak test](bspmux-soak-30m.png)

12 panes across 3 workspaces (6 streaming log/build panes + 4 `nvim` + 2 `fish`), with periodic workspace switches and resizes for 1800 seconds (361 samples, 98.65 MB PTY output drained).

- **RSS:** `17.91 MB` -> `28.59 MB` (peak and end). 2nd half (15m -> 30m): `+1.00 MB` (`+0.061 MB/min`). Flat at `28.59 MB` for the last 7.4 minutes (`0.00 MB` delta).
- **FDs:** `20 -> 20` (peak 20, zero leaks).
- **CPU:** avg `3.45%`, p95 `4.20%`, max `5.41%`.
- **Redraw latency:** p95 `3.47 ms` (avg `4.40 ms`). One 15s host event at `t=435-450s` caused an RSS dip (`27.94 -> 24.91 MB`) and 4 spikes up to `603.40 ms`.
- **Clean exit (`Alt+m`):** `exit_code=0` in `63.8 ms`.

Raw samples: [`soak_30m.csv`](soak_30m.csv).
