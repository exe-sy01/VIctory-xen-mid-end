# VIctory-xen-mid-end

A build of RAZDA4A XEN aimed at steady frame times on a mid-range PC, rather
than the highest frame rate. Modified from RAZDA4A XEN since 2026-11-29. Not
affiliated with or endorsed by any of the projects below, or by Microsoft, AMD
or any game company.

No game content is included, and none may be added
([docs/asset-policy.md](docs/asset-policy.md)). You supply your own files.

## Credits

* **[VIctory](https://github.com/Marvisak/VIctory)** by
  [Marvisak](https://github.com/Marvisak): the original project everything
  here is built on.
* **[RAZDA4A XEN](https://github.com/crossducking/RAZDA4A-XEN)** by
  [crossducking](https://github.com/crossducking): the fork this is based on.
  Nearly all of the code here, the launcher and most of the settings are theirs.
* [victory-amd](https://github.com/eikkapine/victory-amd) by eikkapine: where
  the upload buffer bug was found; XEN fixed it as well.

## Tested on one PC only

Everything here was tested, and every number measured, on this PC:

| | |
|---|---|
| CPU | AMD Ryzen 9 5900X (12 cores) |
| GPU | AMD Radeon RX 9070 XT 16 GB |
| RAM | 64 GB DDR4-3200 (4 x 16 GB) |
| Motherboard | MSI MAG B550 Tomahawk |
| Storage | SanDisk Extreme 2 TB, external USB SSD (game, build and cache) |
| Monitor | 2560x1440, 144 Hz |
| OS | Windows 11 Pro, build 26200 |
| GPU driver | AMD Adrenalin 26.11.2 (as of 2026-11-30) |

Settings: Series S profile, 1280x720 upscaled to 1920x1080 by FSR, balanced
profile, frame generation on. Other PCs may behave differently. The exes are
built for Zen 3 (`target-cpu=znver3`) and need AVX2.

## What to expect

About 15 to 17 fps native (30 or so shown with frame generation), 12 to 13 in
the heaviest scenes. No multi-second freezes in the last five long test runs
and few hitches. The limit is one CPU thread. Close chat clients and other
background programs: they cost more than most code changes gain. Details and
failed attempts: [docs/findings.md](docs/findings.md).

## What differs from RAZDA4A XEN

Base: XEN Wave 11 source, upstream `8acf1e7` (tag `wave11-base`). Upstream source is
imported as single commits that name the original; its full history is in
[XEN](https://github.com/crossducking/RAZDA4A-XEN).

| Commit | Change |
|---|---|
| `f5d4c13` | View table leak fix (XEN's own `5e19c4a`, cherry-picked) |
| `804fa7a` | Waiters for guarded blocks' claims sleep instead of spinning (tag `stable2`) |
| `7e2229e` | List upload buffers are pooled again (as XEN `6dcc320` / victory-amd `ecd57c1`; tag `stable4`) |

The launcher here also uses shorter pipeline waits.

## Builds in the release

Rebuilt from the tags with profile-guided optimisation. They are not the exact
files the logs were recorded with: those were the same commits and profiles,
built with local paths in them. Only `stable2` and `stable4` are meant for use.

| File | Source | State |
|---|---|---|
| `stable4` | `7e2229e` | Newest; about 5 minutes of play measured |
| `stable2` | `804fa7a` | Most tested, about 2 hours |
| `stable1-leakfix` | `f5d4c13` | Can freeze for seconds |
| `wave11-base` | `8acf1e7` | XEN Wave 11 without changes; long hitches |
| `stable3-rt-skip` | `43550ca` | Ran badly, but never in a fair test |
| `wave13-base` | `b0f1019` | XEN Wave 13 without changes; slower here |
| `wave14-claimfix` | `dedc971` | XEN Wave 14 source plus the claim fix; never run |

Also there: the PGO profiles, and logs of the test runs cut down to
performance lines. The exes are unsigned; you can build them yourself instead.

## Build and run

1. `tools\build.ps1` (or a profile-guided build, [docs/pgo.md](docs/pgo.md)).
2. Put `target\plain\release\victory.exe` in a folder as `RAZDA4A_XEN.exe`,
   next to the `fidelityfx` and `D3D12` folders of a
   [XEN](https://github.com/crossducking/RAZDA4A-XEN) release and the files in
   `launch\`.
3. Copy `config.example.bat` to `config.bat` and edit it.
4. Run `warm_shaders.bat`, then `stable.bat --no-gui`.

`tools\compare_runs.py` compares the logs of runs; `tools\counters.txt` is a
counter list for `typeperf -cf`.

## License

GPL-3.0-or-later ([LICENSE](LICENSE)), as VIctory and RAZDA4A XEN.
`crates/victory-formats/src/bcpack-tables.bin` comes from upstream and is not
covered by it (see the asset policy).
