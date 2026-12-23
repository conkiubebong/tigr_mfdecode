# Runs the tigr_mfdecode tests (Windows x64 with the Media Foundation H.264 decoder):
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai <daomai.exe>]
param([string]$Daomai = 'daomai')
Set-Location (Split-Path -Parent $PSScriptRoot)
$fail = 0
foreach ($test in 'tests/probe.tg', 'tests/nv12_convert.tg', 'tests/decode_frame.tg') {
    Write-Host "== $test"
    & $Daomai run --path . $test
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: $test (exit $LASTEXITCODE)"; $fail++ }
}
# Threads need a compiled program: `daomai run` cannot start them.
foreach ($name in 'nv12_smooth', 'batch_decode') {
Write-Host "== tests/$name.tg"
$exe = Join-Path ([IO.Path]::GetTempPath()) "${name}_$PID.exe"
& $Daomai build "tests/$name.tg" --path . --release -o $exe
if ($LASTEXITCODE -eq 0) { & $exe }
if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: tests/$name.tg (exit $LASTEXITCODE)"; $fail++ }
Remove-Item -Force -ErrorAction SilentlyContinue $exe
}
if ($fail) { Write-Host "$fail test(s) failed"; exit 1 }
Write-Host 'tigr_mfdecode: all tests passed'
exit 0