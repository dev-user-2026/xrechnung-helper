param([string]$Message = "Update")
$appDir = "C:\MyProjects\Development\xrechnungen\xrechnung"
$helpDir = "C:\MyProjects\Development\xrechnungen\xrechnung-helper"
$exePath = "$appDir\bin\XRechnungEmbedder.exe"

Get-Process -Name "XRechnungEmbedder" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 300

$props = "$appDir\Directory.Build.props"
if (Test-Path $props) {
    $xml = [System.IO.File]::ReadAllText($props)
    if ($xml -match '<Version>0\.(\d+)\.0\.0</Version>') {
        $next = [int]$matches[1] + 1
        $xml = $xml -replace '<Version>0\.\d+\.0\.0</Version>', "<Version>0.$next.0.0</Version>"
        $xml = $xml -replace '<InformationalVersion>0\.\d+\.0\.0</InformationalVersion>', "<InformationalVersion>0.$next.0.0</InformationalVersion>"
        [System.IO.File]::WriteAllText($props, $xml, (New-Object System.Text.UTF8Encoding $false))
    }
}

Set-Location $appDir
$buildOut = if (Test-Path "$appDir\build.ps1") { & "$appDir\build.ps1" -NoRun 2>&1 | Out-String } else { dotnet build 2>&1 | Out-String }

if ($LASTEXITCODE -eq 0) {
    git add -A
    git commit -m $Message 2>$null
    git push -u origin main
    & "$helpDir\sync.ps1" -Message $Message
    if (Test-Path $exePath) {
        Start-Process -FilePath $exePath -ArgumentList "--watch" -WorkingDirectory "$appDir\bin"
        Write-Host "XRechnungEmbedder.exe --watch wurde gestartet!" -ForegroundColor Green
    }
} else {
    Set-Clipboard -Value $buildOut
    git checkout -- .
    Write-Host "BUILD FEHLER! Ausgabe in Zwischenablage kopiert und Aenderungen verworfen." -ForegroundColor Red
}