"""Compare runs from their logs (VICTORY_LOG=info).

Usage: python -I compare_runs.py run1.log run2.log ...

Compare fps at matched draw counts only, and only for runs made with the same
background load: both change the result more than most code changes do.
"""
import datetime
import re
import sys

BINS = (2000, 4000, 6000, 8000, 10000)


def quantile(values, p):
    return sorted(values)[min(len(values) - 1, int(len(values) * p))] if values else float("nan")


def report(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        lines = [line for line in f if re.match(r"20\d\d-\d\d-\d\dT", line)]
    if not lines:
        print(f"== {path}: no log lines")
        return
    times = [datetime.datetime.fromisoformat(line[:26]) for line in lines]
    text = "".join(lines)

    pacing = []
    for line, at in zip(lines, times):
        m = re.search(
            r"present pacing: n=\d+ avg=[\d.]+.*?p50=([\d.]+) ms p95=([\d.]+) ms p99=([\d.]+).*? max=([\d.]+)", line
        )
        if m:
            pacing.append((at, *map(float, m.groups())))
    start = pacing[0][0] + datetime.timedelta(seconds=60) if pacing else None
    # Windows in the world: menus run far faster than 25 ms a frame.
    world = [p for p in pacing if p[0] > start and p[1] > 25]

    frames = []
    for m in re.finditer(r" ([\d.]+) fps, [\d.]+ ms/frame \(([\d.]+) preparing: copies ([\d.]+) ms.*? (\d+) draws/frame", text):
        fps, prep, copies, draws = map(float, m.groups())
        if draws > 1500:
            frames.append((fps, prep, copies, draws))

    print(f"== {path}: {(times[-1] - times[0]).total_seconds() / 60:.1f} min, {len(world)} windows in the world")
    if not world or not frames:
        print("   not enough data")
        return
    print(
        f"   median fps {quantile([f[0] for f in frames], .5):.1f} at {quantile([f[3] for f in frames], .5):.0f} draws, "
        f"preparing {quantile([f[1] for f in frames], .5):.1f} ms (copies {quantile([f[2] for f in frames], .5):.1f} ms)"
    )
    for low in BINS:
        rows = [f for f in frames if low <= f[3] < low + 2000]
        if len(rows) >= 10:
            print(
                f"   {low}-{low + 2000} draws ({len(rows)}): {quantile([f[0] for f in rows], .5):.1f} fps, "
                f"preparing {quantile([f[1] for f in rows], .5):.1f} ms"
            )
    p50, p95, p99 = (quantile([p[i] for p in world], 0.5) for i in (1, 2, 3))
    print(f"   frame time p50 {p50:.0f} ms, p95 {p95:.0f} ms, p99 {p99:.0f} ms")
    over = ", ".join(f">{ms} ms: {sum(p[4] > ms for p in world)}" for ms in (400, 700, 1000, 3000))
    print(f"   windows with a worst frame {over}; worst {max(p[4] for p in world):.0f} ms")

    spins = [int(s) for s in re.findall(r"spins for claims (\d+)", text)]
    views = re.findall(r"TEX_HEALTH.*?views=(\d+)", text)
    long_waits = len(re.findall(r"claims of guarded blocks waited", text))
    print(
        f"   spins for claims: median {quantile(spins, .5):.0f}, max {max(spins, default=0)} (freezes: over 300,000); "
        f"long claim waits logged: {long_waits}; views at the end: {views[-1] if views else '?'}"
    )


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for name in sys.argv[1:]:
        report(name)
