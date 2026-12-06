param([string]$Conn = "")
$ErrorActionPreference = "Stop"
$startupDir = [Environment]::GetFolderPath("Startup")
$lnkPath    = Join-Path $startupDir "XRechnung-Watcher.lnk"
$startPs1   = "C:\MyProjects\Development\xrechnungen\xrechnung-helper\start.ps1"

$psArgs = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$startPs1`""
if (-not [string]::IsNullOrWhiteSpace($Conn)) { $psArgs += " -Conn `"$Conn`"" }

$wsh = New-Object -ComObject WScript.Shell
$sc  = $wsh.CreateShortcut($lnkPath)
$sc.TargetPath       = "powershell.exe"
$sc.Arguments        = $psArgs
$sc.WorkingDirectory = "C:\MyProjects\Development\xrechnungen\xrechnung-helper"
$sc.WindowStyle      = 7
$sc.Description      = "XRechnung Watcher Autostart"
$sc.Save()

Write-Host "Autostart eingerichtet: $lnkPath" -ForegroundColor Green
