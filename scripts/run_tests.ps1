# รัน GUT unit tests แบบ headless (S1.4) — ใช้ใน CI/local
# ใช้: pwsh scripts/run_tests.ps1   (หรือชี้ $env:GODOT_BIN ไปที่ godot ของคุณ)

$ErrorActionPreference = "Stop"
$proj = Split-Path -Parent $PSScriptRoot

$godot = $env:GODOT_BIN
if (-not $godot) {
	$godot = "C:\Users\timec\Downloads\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe"
}
if (-not (Test-Path $godot)) {
	Write-Error "ไม่พบ Godot ที่ '$godot' — ตั้ง `$env:GODOT_BIN ให้ชี้ไปที่ตัว console exe"
}

& $godot --headless --path $proj -s res://addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json
exit $LASTEXITCODE
