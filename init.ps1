$ErrorActionPreference = "Stop"
$h = (Get-Location).Path; $app = (Split-Path -Leaf $h) -replace '-helper$',''
$Host.UI.RawUI.WindowTitle = $app
$u8 = New-Object System.Text.UTF8Encoding($false); $ls = [System.Collections.Generic.List[string]]::new()
foreach ($fn in @("ki_contracts.txt", "work.txt", "$app-src.txt")) { $fp = Join-Path $h $fn; if (Test-Path $fp) { $ls.Add("=== $fn ==="); $ls.AddRange([string[]][IO.File]::ReadAllLines($fp, $u8)) } }
$initOut = Join-Path $h "init.txt"; [IO.File]::WriteAllLines($initOut, [string[]]$ls.ToArray(), $u8)
if ($ls.Count -gt 0) { [IO.File]::ReadAllText($initOut, $u8) | Set-Clipboard }
Write-Host "Init OK ($app) -> init.txt geschrieben & ins Clipboard kopiert." -ForegroundColor Green
