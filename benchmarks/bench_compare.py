#!/usr/bin/env python3
"""Fair, isolated PTY benchmark comparing bspmux, tmux, and zellij.
Uses identical shell (/usr/bin/sh), terminal size (120x36), and scrollback (2000).
Fixes:
- Unique PID deduplication (never double-counts tmux/zellij server RSS)
- ANSI-stripped output token matching with split-string echo (echo A''B -> AB)
- Dismisses Zellij 0.46 welcome modal and persists cache so startup is fair
"""
import errno
import fcntl
import json
import os
import pty
import re
import select
import signal
import statistics
import struct
import subprocess
import tempfile
import termios
import time
from pathlib import Path

COLS, ROWS = 120, 36
SHELL = "/usr/bin/sh"
SCROLLBACK = 2000
ANSI_RE = re.compile(rb"\x1b(?:\[[0-?]*[ -/]*[@-~]|\][^\x07\x1b]*(?:\x07|\x1b\\)|_[^\x1b]*\x1b\\|.)")


def strip_ansi(b: bytes) -> bytes:
    return ANSI_RE.sub(b"", b)


def set_winsize(fd, rows, cols):
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))


def proc_rss_mb(pid):
    try:
        with open(f"/proc/{pid}/status") as f:
            for line in f:
                if line.startswith("VmRSS:"):
                    return int(line.split()[1]) / 1024.0
    except OSError:
        return 0.0
    return 0.0


def find_tree_pids(root_pid):
    children = {}
    for entry in os.listdir("/proc"):
        if not entry.isdigit():
            continue
        pid = int(entry)
        try:
            with open(f"/proc/{pid}/stat") as f:
                stat = f.read()
            rparen = stat.rfind(")")
            fields = stat[rparen + 2 :].split()
            ppid = int(fields[1])
            children.setdefault(ppid, []).append(pid)
        except OSError:
            continue

    out = []
    stack = [root_pid]
    seen = set()
    while stack:
        p = stack.pop()
        if p in seen:
            continue
        seen.add(p)
        try:
            with open(f"/proc/{p}/comm") as f:
                comm = f.read().strip()
        except OSError:
            continue
        out.append((p, comm))
        for ch in children.get(p, []):
            stack.append(ch)
    return out


def unique_mux_rss(tool, root_pid, sock_name, zj_session):
    """Returns (total_mb, detail_str) with zero double counting."""
    pids = set()
    target_prefix = {"bspmux": "bspmux", "tmux": "tmux", "zellij": "zellij"}[tool]
    for pid, comm in find_tree_pids(root_pid):
        if comm.startswith(target_prefix):
            pids.add(pid)
    if tool == "tmux":
        try:
            out = subprocess.check_output(
                ["tmux", "-L", sock_name, "display-message", "-p", "#{pid}"],
                stderr=subprocess.DEVNULL,
                timeout=2,
            ).decode().strip()
            pids.add(int(out))
        except Exception:
            pass
    elif tool == "zellij":
        for entry in os.listdir("/proc"):
            if not entry.isdigit():
                continue
            pid = int(entry)
            try:
                with open(f"/proc/{pid}/cmdline", "rb") as f:
                    cmd = f.read().decode(errors="ignore")
                if "zellij" in cmd and "--server" in cmd and zj_session in cmd:
                    pids.add(pid)
            except OSError:
                continue
    total = sum(proc_rss_mb(p) for p in pids)
    return total, len(pids)


class MuxSession:
    def __init__(self, tool, tmpdir, run_id, shared_zj_dirs=None):
        self.tool = tool
        self.tmpdir = Path(tmpdir)
        self.run_id = run_id
        self.shared_zj_dirs = shared_zj_dirs
        self.master = None
        self.proc = None
        self.sock_name = f"bench_tmux_{os.getpid()}_{run_id}"
        self.zj_session = f"bzj{os.getpid()}{run_id}"
        self.buf = bytearray()

    def build_cmd_env(self):
        env = os.environ.copy()
        env["TERM"] = "xterm-256color"
        env["COLORTERM"] = "truecolor"
        env["SHELL"] = SHELL

        xdg_cfg = self.tmpdir / f"cfg_{self.tool}_{self.run_id}"
        xdg_data = self.tmpdir / f"data_{self.tool}_{self.run_id}"
        xdg_cache = self.tmpdir / f"cache_{self.tool}_{self.run_id}"
        xdg_run = self.tmpdir / f"run_{self.tool}_{self.run_id}"
        for d in (xdg_cfg, xdg_data, xdg_cache, xdg_run):
            d.mkdir(parents=True, exist_ok=True)

        if self.tool == "zellij" and self.shared_zj_dirs:
            xdg_cfg, xdg_data, xdg_cache, xdg_run = self.shared_zj_dirs

        env["XDG_CONFIG_HOME"] = str(xdg_cfg)
        env["XDG_DATA_HOME"] = str(xdg_data)
        env["XDG_CACHE_HOME"] = str(xdg_cache)
        env["XDG_RUNTIME_DIR"] = str(xdg_run)

        if self.tool == "bspmux":
            bcfg = xdg_cfg / "bspmux"
            bcfg.mkdir(parents=True, exist_ok=True)
            (bcfg / "init.lua").write_text(
                f'bspmux.options({{ shell = "{SHELL}", scrollback = {SCROLLBACK} }})\n'
            )
            cmd = ["/home/lonely/.local/bin/bspmux"]
        elif self.tool == "tmux":
            tcfg = xdg_cfg / "tmux.conf"
            tcfg.write_text(
                f"set -g default-shell {SHELL}\n"
                f"set -g history-limit {SCROLLBACK}\n"
                f"set -g escape-time 0\n"
            )
            cmd = ["tmux", "-L", self.sock_name, "-f", str(tcfg), "new-session"]
        elif self.tool == "zellij":
            zcfg = xdg_cfg / "zellij"
            zcfg.mkdir(parents=True, exist_ok=True)
            cfg_file = zcfg / "config.kdl"
            cfg_file.write_text(
                f'default_shell "{SHELL}"\n'
                f"scroll_buffer_size {SCROLLBACK}\n"
                f"show_startup_tips false\n"
                f"show_release_notes false\n"
            )
            cmd = [
                "/home/lonely/.local/bin/zellij",
                "--config",
                str(cfg_file),
                "--session",
                self.zj_session,
            ]
        return cmd, env

    def start(self):
        cmd, env = self.build_cmd_env()
        master, slave = pty.openpty()
        set_winsize(master, ROWS, COLS)
        set_winsize(slave, ROWS, COLS)
        flags = fcntl.fcntl(master, fcntl.F_GETFL)
        fcntl.fcntl(master, fcntl.F_SETFL, flags | os.O_NONBLOCK)
        self.master = master
        self.proc = subprocess.Popen(
            cmd,
            stdin=slave,
            stdout=slave,
            stderr=slave,
            env=env,
            cwd=str(self.tmpdir),
            preexec_fn=os.setsid,
            close_fds=True,
        )
        os.close(slave)

    def drain(self, timeout=0.02):
        r, _, _ = select.select([self.master], [], [], timeout)
        if not r:
            return b""
        chunks = []
        while True:
            try:
                data = os.read(self.master, 65536)
                if not data:
                    break
                chunks.append(data)
            except OSError as e:
                if e.errno in (errno.EAGAIN, errno.EWOULDBLOCK):
                    break
                break
        blob = b"".join(chunks)
        if blob:
            self.buf.extend(blob)
            if len(self.buf) > 512 * 1024:
                del self.buf[:-256 * 1024]
        return blob

    def send(self, data: bytes):
        os.write(self.master, data)

    def wait_for_stripped(self, token: bytes, timeout=15.0):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            self.drain(0.005)
            if token in strip_ansi(bytes(self.buf)):
                return True
        return False

    def rss_mb(self):
        return unique_mux_rss(self.tool, self.proc.pid, self.sock_name, self.zj_session)

    def close(self):
        if self.tool == "tmux":
            subprocess.run(
                ["tmux", "-L", self.sock_name, "kill-server"],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
        elif self.tool == "zellij":
            env = os.environ.copy()
            if self.shared_zj_dirs:
                env["XDG_CONFIG_HOME"] = str(self.shared_zj_dirs[0])
                env["XDG_DATA_HOME"] = str(self.shared_zj_dirs[1])
                env["XDG_CACHE_HOME"] = str(self.shared_zj_dirs[2])
                env["XDG_RUNTIME_DIR"] = str(self.shared_zj_dirs[3])
            subprocess.run(
                ["/home/lonely/.local/bin/zellij", "kill-session", self.zj_session],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                env=env,
            )
        if self.proc and self.proc.poll() is None:
            try:
                os.killpg(os.getpgid(self.proc.pid), signal.SIGTERM)
                self.proc.wait(timeout=1.5)
            except Exception:
                try:
                    os.killpg(os.getpgid(self.proc.pid), signal.SIGKILL)
                except Exception:
                    pass
        if self.master is not None:
            try:
                os.close(self.master)
            except OSError:
                pass
            self.master = None


def pctl(vals, p):
    if not vals:
        return 0.0
    s = sorted(vals)
    idx = min(len(s) - 1, int(round((p / 100.0) * (len(s) - 1))))
    return s[idx]


def prime_zellij(tmpdir):
    """Run Zellij once to dismiss the 'Welcome to Zellij' onboarding via Ctrl+c (Don't Show Again)."""
    dirs = [
        Path(tmpdir) / "zj_cfg",
        Path(tmpdir) / "zj_data",
        Path(tmpdir) / "zj_cache",
        Path(tmpdir) / "zj_run",
    ]
    for d in dirs:
        d.mkdir(parents=True, exist_ok=True)
    s = MuxSession("zellij", tmpdir, "prime", shared_zj_dirs=dirs)
    s.start()
    time.sleep(1.5)
    s.drain(0.1)
    # Ctrl+c = Don't Show Again on Welcome modal
    s.send(b"\x03")
    time.sleep(0.5)
    s.send(b"\x1b")
    time.sleep(0.3)
    s.close()
    time.sleep(0.4)
    return dirs


def bench_tool(tool, tmpdir, shared_zj_dirs=None):
    res = {"tool": tool}
    print(f"\n=== Benchmarking {tool} ===")

    # 1. Cold start (7 runs): wait for split-string echo output __R{i}__OK
    startups = []
    for i in range(7):
        s = MuxSession(tool, tmpdir, f"start{i}", shared_zj_dirs=shared_zj_dirs)
        t0 = time.monotonic()
        s.start()
        tok = f"__R{i}__OK".encode()
        cmd = f"echo __R{i}__''OK\r".encode()
        next_probe = t0 + 0.03
        ok = False
        dismissed = False
        while time.monotonic() - t0 < 10.0:
            now = time.monotonic()
            s.drain(0.005)
            stripped = strip_ansi(bytes(s.buf))
            if tool == "zellij" and not dismissed and b"Welcome to Zellij" in stripped:
                s.send(b"\x03")
                dismissed = True
                next_probe = now + 0.05
            if now >= next_probe:
                s.send(cmd)
                next_probe = now + 0.08
            if tok in stripped:
                ok = True
                break
        dt_ms = (time.monotonic() - t0) * 1000.0
        s.close()
        if ok:
            startups.append(dt_ms)
            print(f"  startup[{i}]: {dt_ms:.1f} ms")
        else:
            print(f"  startup[{i}]: TIMEOUT")
        time.sleep(0.15)
    res["startup_median_ms"] = round(statistics.median(startups), 1) if startups else None
    res["startup_p95_ms"] = round(pctl(startups, 95), 1) if startups else None

    # 2. Persistent session: idle RSS, keystroke latency, 500k flood, resize storm
    s = MuxSession(tool, tmpdir, "main", shared_zj_dirs=shared_zj_dirs)
    s.start()
    time.sleep(0.9)
    s.drain(0.1)
    if tool == "zellij" and b"Welcome to Zellij" in strip_ansi(bytes(s.buf)):
        s.send(b"\x03")
        time.sleep(0.4)
        s.drain(0.1)
    s.buf.clear()
    s.send(b"echo __ALIVE__''99\r")
    assert s.wait_for_stripped(b"__ALIVE__99", timeout=10.0), f"{tool} failed alive check"

    idle_samples = []
    n_procs = 0
    for _ in range(3):
        mb, np = s.rss_mb()
        idle_samples.append(mb)
        n_procs = max(n_procs, np)
        time.sleep(0.2)
    res["idle_rss_mb"] = round(statistics.median(idle_samples), 2)
    res["mux_procs"] = n_procs
    print(f"  idle_rss (1 pane, {n_procs} proc): {res['idle_rss_mb']:.2f} MB")

    # 3. Keystroke-to-screen latency (30 single bytes)
    lat_ms = []
    for k in range(30):
        ch = bytes([ord("a") + (k % 26)])
        s.drain(0.01)
        s.buf.clear()
        t0 = time.monotonic()
        s.send(ch)
        if s.wait_for_stripped(ch, timeout=2.0):
            lat_ms.append((time.monotonic() - t0) * 1000.0)
        time.sleep(0.015)
    s.send(b"\x15\r")
    time.sleep(0.2)
    s.drain(0.1)
    res["key_lat_median_ms"] = round(statistics.median(lat_ms), 2) if lat_ms else None
    res["key_lat_p95_ms"] = round(pctl(lat_ms, 95), 2) if lat_ms else None
    print(f"  keystroke latency: median={res['key_lat_median_ms']} ms, p95={res['key_lat_p95_ms']} ms")

    # 4. Throughput flood (1 pane): seq 1 500000 (3 runs)
    flood_times = []
    flood_peak_rss = 0.0
    for f_i in range(3):
        s.buf.clear()
        tok = f"__FL_{f_i}__DONE".encode()
        t0 = time.monotonic()
        s.send(f"seq 1 500000; echo __FL_{f_i}__''DONE\r".encode())
        deadline = t0 + 45.0
        ok = False
        while time.monotonic() < deadline:
            s.drain(0.005)
            r, _ = s.rss_mb()
            if r > flood_peak_rss:
                flood_peak_rss = r
            if tok in strip_ansi(bytes(s.buf)):
                ok = True
                break
        dt = time.monotonic() - t0
        if ok:
            flood_times.append(dt)
            print(f"  flood[{f_i}] (500k lines): {dt:.3f} s (peak RSS {flood_peak_rss:.2f} MB)")
        else:
            print(f"  flood[{f_i}]: TIMEOUT")
        time.sleep(0.3)

    res["flood_500k_median_s"] = round(statistics.median(flood_times), 3) if flood_times else None
    res["flood_peak_rss_mb"] = round(flood_peak_rss, 2)

    # 5. Resize storm (20 rapid resizes 120x36 <-> 100x30)
    s.buf.clear()
    t0 = time.monotonic()
    for r_i in range(20):
        if r_i % 2 == 0:
            set_winsize(s.master, 30, 100)
        else:
            set_winsize(s.master, ROWS, COLS)
        s.drain(0.005)
        time.sleep(0.015)
    s.send(b"echo __RS__''OK\r")
    ok = s.wait_for_stripped(b"__RS__OK", timeout=5.0)
    rs_ms = (time.monotonic() - t0) * 1000.0
    res["resize_storm_ms"] = round(rs_ms, 1) if ok else None
    print(f"  resize_storm (20x): {res['resize_storm_ms']} ms")

    s.close()
    return res


def main():
    scratch = Path("/home/lonely/.gemini/antigravity-cli/brain/a6816594-d022-435f-87e6-4c6e167446e1/scratch")
    with tempfile.TemporaryDirectory(prefix="mux_bench_") as tmp:
        zj_dirs = prime_zellij(tmp)
        results = [
            bench_tool("bspmux", tmp),
            bench_tool("tmux", tmp),
            bench_tool("zellij", tmp, shared_zj_dirs=zj_dirs),
        ]
    out = scratch / "bench_compare.json"
    out.write_text(json.dumps(results, indent=2))
    print("\n=== SUMMARY JSON ===")
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
