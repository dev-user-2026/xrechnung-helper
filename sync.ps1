param([string]$Message = "Sync")
$appDir = "C:\MyProjects\Development\xrechnungen\xrechnung"
$helpDir = "C:\MyProjects\Development\xrechnungen\xrechnung-helper"
$outFile = "$helpDir\sync_src.txt"
$transferDir = "Z:\D\hmwtransfer"
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
$sb = New-Object System.Text.StringBuilder

Get-ChildItem -Path $appDir -Recurse -File | Where-Object {
    $_.FullName -notmatch '\\(bin|obj|\.vs|\.git)\\' -and $_.Extension -in @('.cs','.axaml','.xaml','.csproj','.sln','.props','.json','.xml')
} | Sort-Object FullName | ForEach-Object {
    $rel = $_.FullName.Substring($appDir.Length + 1)
    [void]$sb.AppendLine("=== FILE: $rel ===")
    [void]$sb.AppendLine([System.IO.File]::ReadAllText($_.FullName))
}

$final = $sb.ToString() -replace "`r?`n", "`r`n"
[System.IO.File]::WriteAllText($outFile, $final, $utf8NoBom)
Set-Clipboard -Value $final

if (-not (Test-Path $transferDir)) { New-Item -ItemType Directory -Path $transferDir -Force | Out-Null }
Copy-Item -Path $outFile -Destination "$transferDir\sync_src.txt" -Force

Set-Location $helpDir
git add -A
git commit -m $Message 2>$null
git push -u origin main
Write-Host "Sync fertig, nach $transferDir kopiert und in Zwischenablage!" -ForegroundColor Green