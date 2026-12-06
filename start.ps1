param([string]$Conn = "")
$ErrorActionPreference = "Stop"
$baseDir = "C:\MyProjects\Development\xrechnungen\xrechnung"
$exe = Join-Path $baseDir "bin\xrechnung.exe"
if (-not (Test-Path $exe)) { $exe = Join-Path $baseDir "bin\publish\xrechnung.exe" }
if (-not (Test-Path $exe)) { Write-Error "xrechnung.exe nicht gefunden! Bitte zuerst bauen."; exit 1 }

Get-Process -Name "xrechnung" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 200

$argsList = @("--watch")
if (-not [string]::IsNullOrWhiteSpace($Conn)) { $argsList += @("--conn", $Conn) }

Start-Process -FilePath $exe -ArgumentList $argsList -WorkingDirectory (Split-Path $exe)
Write-Host "xrechnung.exe im Hintergrund gestartet (--watch)." -ForegroundColor Green
