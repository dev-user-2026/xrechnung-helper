$ErrorActionPreference = "Stop"
$h = (Get-Location).Path; $app = (Split-Path -Leaf $h) -replace '-helper$',''
$p = [IO.Path]::GetFullPath((Join-Path $h "..\$app")); $u8 = New-Object System.Text.UTF8Encoding($false)
$Host.UI.RawUI.WindowTitle = $app
Get-Process -Name $app -ErrorAction SilentlyContinue | Stop-Process -Force
$log = Join-Path $h "build.log"; if (Test-Path $log) { Remove-Item $log -Force }
$out = & dotnet build (Join-Path $p "$app.csproj") -c Release 2>&1; $rc = $LASTEXITCODE
$srcDump = Join-Path $h "$app-src.txt"; $ls = [System.Collections.Generic.List[string]]::new()
Get-ChildItem -Path $p -Recurse -File | Where-Object { $_.Extension -in @('.cs','.axaml','.csproj','.props','.ps1','.sh','.manifest') -and $_.FullName -notmatch '\\(bin|obj|\.git)\\' } | Sort-Object FullName | ForEach-Object { $rel = $_.FullName.Substring($p.Length + 1); $ls.Add("=== FILE: $rel ==="); $ls.AddRange([string[]][IO.File]::ReadAllLines($_.FullName, $u8)) }
[IO.File]::WriteAllLines($srcDump, [string[]]$ls.ToArray(), $u8)
if ($rc -ne 0) { $txt = ($out | Out-String); [IO.File]::WriteAllText($log, $txt, $u8); $txt | Set-Clipboard; Write-Error "Build fehlgeschlagen -> build.log erstellt & kopiert."; exit $rc }
foreach ($d in @($p, $h)) { $r = New-Object UriBuilder("https","github.com",-1,"dev-user-2026/$(Split-Path -Leaf $d).git"); git -C $d remote set-url origin $r.Uri.ToString() 2>$null; if ($LASTEXITCODE -ne 0) { git -C $d remote add origin $r.Uri.ToString() }; git -c core.safecrlf=false -C $d add -A; git -C $d commit -m "Sync $app" 2>$null; git -C $d push -u origin HEAD }
$exe = Join-Path $p "bin\$app.exe"; if (Test-Path $exe) { Start-Process $exe -ArgumentList "--watch" }
Write-Host "Build, Sync & Start OK ($app)" -ForegroundColor Green
