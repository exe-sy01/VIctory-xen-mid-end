<#
Builds the runtime.

  tools\build.ps1                                   plain release build
  tools\build.ps1 -UseProfile C:\pgo\merged.profdata -Raw C:\pgo\x.profraw
                                                    PGO build, checks the profile is really used
  tools\build.ps1 -Record C:\pgo                    instrumented build that writes profiles there

The exe is left in the target folder; nothing is installed. See docs/pgo.md.
#>
param(
    [string]$UseProfile,
    [string]$Raw,
    [string]$Record,
    [string]$Cpu = 'znver3',
    [int]$LeastMatches = 500,
    [switch]$SkipTests
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Set-Location $root
if ($UseProfile -and $Record) { throw 'Give -UseProfile or -Record, not both.' }
if ($UseProfile -and -not $Raw) { throw '-UseProfile needs -Raw: one of the .profraw files it was merged from, to check the names.' }

# A use build must never set this: it renames the crates, and the profile is then ignored without a word.
Remove-Item env:CARGO_PROFILE_RELEASE_LTO -ErrorAction SilentlyContinue

if (-not $SkipTests) {
    # Both fail on the base commit too.
    $known = 'host::batch::textures_are_kept_while_the_card_has_room', 'host::batch::the_default_keep_lines_are_as_before'
    $env:RUSTFLAGS = ''
    $env:CARGO_TARGET_DIR = "$root\target\test"
    foreach ($package in 'victory-gpu', 'victory-hle') {
        # One thread: some tests share counters.
        $out = cargo test --locked -p $package --lib -- --test-threads=1 2>&1
        $result = @($out | Select-String 'test result')
        $failed = @($out | Select-String '^    (\S+::\S+)$' | ForEach-Object { $_.Matches[0].Groups[1].Value } | Select-Object -Unique)
        if (-not $result) { $out | Select-Object -Last 20; throw "$package tests did not run" }
        "$package $($result[-1])"
        $new = @($failed | Where-Object { $_ -notin $known })
        if ($new) { throw "$package has new test failures: $($new -join ', ')" }
    }
}

$kind = if ($Record) { 'pgo-record' } elseif ($UseProfile) { 'pgo-use' } else { 'plain' }
$env:CARGO_TARGET_DIR = "$root\target\$kind"
$flags = "-C target-cpu=$Cpu"
if ($Record) {
    New-Item -ItemType Directory -Force $Record | Out-Null
    $flags += " -Cprofile-generate=$Record --cfg victory_pgo_record"
}
if ($UseProfile) { $flags += " -Cprofile-use=$UseProfile -Cllvm-args=-pgo-warn-missing-function=false" }
$env:RUSTFLAGS = $flags
if ($UseProfile) {
    cargo rustc --release --locked -p victory --bin victory -- -Clto=fat
} else {
    cargo build --release --locked -p victory
}
if ($LASTEXITCODE) { throw 'build failed' }

if ($UseProfile) {
    $bin = Join-Path (rustc --print sysroot) 'lib\rustlib\x86_64-pc-windows-msvc\bin'
    $names = [Collections.Generic.HashSet[string]]::new()
    & "$bin\llvm-profdata.exe" show --all-functions $Raw | ForEach-Object { if ($_ -match '^  (\S+):$') { [void]$names.Add($matches[1]) } }
    $lib = Get-ChildItem "$env:CARGO_TARGET_DIR\release\deps" -Filter 'libvictory_gpu-*.rlib' | Sort-Object LastWriteTime | Select-Object -Last 1
    $hits = @(& "$bin\llvm-nm.exe" $lib.FullName 2>$null | ForEach-Object { ($_ -split ' ')[-1] } | Sort-Object -Unique | Where-Object { $names.Contains($_) }).Count
    "profile names matched: $hits"
    if ($hits -lt $LeastMatches) { throw "only $hits names match: the profile is not used" }
}
$exe = Get-Item "$env:CARGO_TARGET_DIR\release\victory.exe"
"$($exe.FullName)  $((Get-FileHash $exe).Hash.Substring(0, 12))"
