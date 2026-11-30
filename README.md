# victory-stable

A personal build of [RAZDA4A XEN](https://github.com/crossducking/RAZDA4A-XEN)
(itself derived from [VIctory](https://github.com/Marvisak/VIctory)), kept for
steady frame times rather than the highest frame rate. Modified from the
original since 2026-11-29. Not affiliated with either project.

No game content is included, and none may be added
([docs/asset-policy.md](docs/asset-policy.md)). You supply your own files.

## What differs from upstream

Base: XEN Wave 11 source, `8acf1e7`.

| Commit | Change |
|---|---|
| `1ad99f0` | View table leak fix (upstream `5e19c4a`, by RAZDA4A XEN) |
| `3fcf8de` | Waiters for guarded blocks' claims sleep instead of spinning (tag `stable2`) |
| `0ec783f` | List upload buffers are pooled again (as XEN `6dcc320` / victory-amd `ecd57c1`; tag `stable4`) |

Launcher: shorter pipeline waits. What was measured is in
[docs/findings.md](docs/findings.md).

Branches: `main` (this), `rt-skip` and `wave14` (both unproven).

## Build and run

1. `tools\build.ps1` (or a profile-guided build, [docs/pgo.md](docs/pgo.md)).
2. Put `target\plain\release\victory.exe` in a folder as `RAZDA4A_XEN.exe`,
   next to the `fidelityfx` and `D3D12` folders of a XEN release and the files
   in `launch\`.
3. Copy `config.example.bat` to `config.bat` and edit it.
4. Run `warm_shaders.bat`, then `stable.bat --no-gui`.

`tools\compare_runs.py` compares the logs of runs; `tools\counters.txt` is a
counter list for `typeperf -cf`.

## Taking upstream changes

`git fetch upstream`, then cherry-pick onto a branch and compare it with
`main` on a quiet PC before merging. Pushing to `upstream` is disabled.

## License

GPL-3.0-or-later ([LICENSE](LICENSE)), as upstream.
`crates/victory-formats/src/bcpack-tables.bin` comes from upstream and is not
covered by it (see the asset policy).
