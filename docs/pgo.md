# Profile-guided builds

Needs the `llvm-tools` component of the pinned toolchain
(`rustup component add llvm-tools`).

1. Record: `tools\build.ps1 -Record C:\pgo`, run that exe, play 10 to 15
   minutes, close the window normally.
2. Merge with the toolchain's `llvm-profdata merge -o merged.profdata *.profraw`.
   The game's profile is the large one (about 5 MB).
3. Build: `tools\build.ps1 -UseProfile C:\pgo\merged.profdata -Raw C:\pgo\<large one>.profraw`.

Profiles are tied to the source they were recorded on. Functions whose
control flow changed lose theirs and compile without it; re-record after a
large update.

## Two traps

* The process ends with `TerminateProcess` (`lifecycle.rs`, `end()`), so a
  plain instrumented build never writes its profile. `--cfg
  victory_pgo_record`, which `-Record` sets, writes it first.
* `CARGO_PROFILE_RELEASE_LTO=fat` on the use build alone renames the crates:
  no function name matches and the profile is ignored silently. The script
  passes `-Clto=fat` to the last crate only and then counts matching names.
