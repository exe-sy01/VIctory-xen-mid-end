# Findings

Measured on a Ryzen 9 5900X, RX 9070 XT 16 GB, 64 GB DDR4-3200, Windows 11.
All fps are native. Single runs on similar, not identical, routes unless said
otherwise.

## Where it got to

| | First long run | `stable2` | `stable4` |
|---|---|---|---|
| Median fps | 10.1 | 17.0 | 15.0 |
| Draws per frame | 5,897 | 5,316 | 6,641 |
| Frame time p50 / p95 (ms) | 85 / 163 | 55 / 91 | 62 / 109 |
| Windows with a frame over 400 ms | 176 of 480 | 1 of 318 | 0 of 64 |
| Worst frame (ms) | 10,148 | 592 | 363 |

The first long run used the upstream exe and launcher of Wave 11 and a colder
cache, so not all of the difference is code. The `stable4` run has only about
five minutes in the world: at 6,000 to 8,000 draws both did 14.7 fps, so no
gain over `stable2` is shown.

## Causes of hitches and freezes

* **Freezes of 3 to 6 s** came with threads spinning on claims of guarded
  blocks (`watch.rs`): about 15,000 spins a frame normally, millions in a
  freeze. Waiters now sleep after 1,024 tries. About 115 minutes over five
  runs have had no freeze over 1 s since. Priority inversion is the suspected
  mechanism; it is not proven.
* **Hitches of 0.3 to 2.3 s** came from the view table growing without bound.
  Fixed by upstream `5e19c4a`, cherry-picked.
* **Hitches of about 400 ms** came with waits for compute pipelines. The
  launcher here sets `VICTORY_COMPUTE_LATE_WAIT_MS=48` and
  `VICTORY_PIPELINE_WAIT_MS=24` (upstream: 400 and the default 500).
* **Background load** explains most of the difference between runs of the
  same exe: 12.0 fps against 14.4 after restarting a chat client stuck at
  130% of a core and closing a game server and a browser.
* **List upload buffers** were never pooled with `VICTORY_CARD_STEPS` at 2 or
  more: `Deferred::drop` offered them while `Step::Fill` still held a clone.
  Same fix as XEN `6dcc320` and victory-amd `ecd57c1`. No fps gain measured.

## Checked and ruled out

* The USB drive: at most about 12 ms average latency, also during hitches.
* Pinning to one CCD was worse; `VICTORY_LANE_CORE=1` did not help.
* `VICTORY_OUTPUT=2560x1440` crashes at startup in Series S mode.

## Not settled

* `rt-skip` (skips recording ray-tracing structures while RT is off): no fair
  test on a quiet PC.
* `wave14` (XEN `4af821b` plus the claim fix): builds, never run.
* Placing helper threads on the second CCD (proposed in victory-amd) and `VICTORY_CARD_STEPS=1`: not tried.

## Limits

One thread submits everything and is the bottleneck. The game's own step is
capped at 1/15 s, so below 15 fps it runs in slow motion.

When a new upstream version changes emitted shaders without raising
`TRANSLATOR_VERSION`, move `cache\pipelines\warm-done.txt` and
`host-pipelines.bin` aside before warming, or stale pipelines count as done.
