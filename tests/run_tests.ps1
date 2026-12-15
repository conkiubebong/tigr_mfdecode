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
if ($fail) { Write-Host "$fail test(s) failed"; exit 1 }
Write-Host 'tigr_mfdecode: all tests passed'
exit 0