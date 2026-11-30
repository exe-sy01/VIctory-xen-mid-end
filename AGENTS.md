# Notes for coding agents

* Never push or post anywhere unless the owner asks. `upstream` is read-only.
* Ask before deleting files or touching saves, caches or the installed exe.
* Stability first: judge a change by frame pacing at matched draw counts on a
  quiet PC, one change at a time.
* Run `cargo xtask policy` before committing. No game content, executables,
  captures or local paths.
* Run victory-gpu tests with `--test-threads=1`. Known failures on the base
  commit are listed in `tools/build.ps1`.
