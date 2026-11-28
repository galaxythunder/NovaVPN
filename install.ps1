$ErrorActionPreference = "Stop"

$Repo = "galaxythunder/NovaVPN"
$AppName = "NovaVPN"

Write-Host "========================================" -ForegroundColor Green
Write-Host "       Installing NovaVPN...           " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ReleaseUrl = "https://api.github.com/repos/$Repo/releases/latest"

try {
    $ReleaseJson = Invoke-RestMethod -Uri $ReleaseUrl -Headers @{"User-Agent"="NovaVPN-Installer"}
} catch {
    Write-Host "Error fetching release information from GitHub: $_" -ForegroundColor Red
    exit 1
}

$Tag = $ReleaseJson.tag_name
$Title = if ($ReleaseJson.name) { $ReleaseJson.name } else { $Tag }
$Notes = $ReleaseJson.body

Write-Host ""
Write-Host " Latest Release: $Title" -ForegroundColor Yellow
if ($Notes) {
    Write-Host " ---------------- Release Notes ----------------" -ForegroundColor DarkGray
    $Notes.Split("`n") | ForEach-Object {
        $line = $_.Trim()
        if ($line) {
            Write-Host "   $line" -ForegroundColor Gray
        }
    }
    Write-Host " -----------------------------------------------" -ForegroundColor DarkGray
}
Write-Host ""

$ExeAsset = $ReleaseJson.assets | Where-Object { $_.name -like "*.exe" } | Select-Object -First 1

if (-not $ExeAsset) {
    Write-Host "Error: Could not find any .exe installer file in the latest GitHub release." -ForegroundColor Red
    exit 1
}

$AssetName = $ExeAsset.name
$DownloadUrl = $ExeAsset.browser_download_url
$TempInstaller = Join-Path $env:TEMP $AssetName

$runningProc = Get-Process -Name "novavpn" -ErrorAction SilentlyContinue
if ($runningProc) {
    Write-Host "Closing running NovaVPN process..." -ForegroundColor Yellow
    Stop-Process -Name "novavpn" -Force
    Start-Sleep -Seconds 1
}

Write-Host "Downloading $AssetName ($([math]::Round($ExeAsset.size / 1MB, 1)) MB)..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempInstaller

Write-Host "Installing NovaVPN..." -ForegroundColor Cyan
Start-Process -FilePath $TempInstaller -ArgumentList "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART" -Wait

Remove-Item -Path $TempInstaller -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host " $Title installed successfully!" -ForegroundColor Green
Write-Host " You can launch NovaVPN from your Start Menu." -ForegroundColor Green
