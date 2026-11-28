$ErrorActionPreference = "Stop"

$Repo = "galaxythunder/NovaVPN"
$AppName = "NovaVPN"

Write-Host "========================================" -ForegroundColor Green
Write-Host "       Installing NovaVPN...           " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

# 1. Fetch latest release info from GitHub API
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ReleaseUrl = "https://api.github.com/repos/$Repo/releases/latest"

try {
    $ReleaseJson = Invoke-RestMethod -Uri $ReleaseUrl -Headers @{"User-Agent"="NovaVPN-Installer"}
} catch {
    Write-Host "Error fetching release info from GitHub: $_" -ForegroundColor Red
    exit 1
}

# 2. Find the .exe installer attached to the latest release
$ExeAsset = $ReleaseJson.assets | Where-Object { $_.name -like "*.exe" } | Select-Object -First 1

if (-not $ExeAsset) {
    Write-Host "Error: Could not find any .exe installer file in the latest GitHub release." -ForegroundColor Red
    exit 1
}

$AssetName = $ExeAsset.name
$DownloadUrl = $ExeAsset.browser_download_url
$TempInstaller = Join-Path $env:TEMP $AssetName

# 3. Close any running NovaVPN processes
$runningProc = Get-Process -Name "novavpn" -ErrorAction SilentlyContinue
if ($runningProc) {
    Write-Host "Closing running NovaVPN process..." -ForegroundColor Yellow
    Stop-Process -Name "novavpn" -Force
    Start-Sleep -Seconds 1
}

# 4. Download installer .exe
Write-Host "Downloading $AssetName ($([math]::Round($ExeAsset.size / 1MB, 1)) MB)..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempInstaller

# 5. Execute Inno Setup installer silently
Write-Host "Installing NovaVPN..." -ForegroundColor Cyan
Start-Process -FilePath $TempInstaller -ArgumentList "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART" -Wait

# 6. Clean up temporary setup file
Remove-Item -Path $TempInstaller -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host " NovaVPN installed successfully!" -ForegroundColor Green
Write-Host " Registered in Control Panel -> Programs & Features." -ForegroundColor Green
Write-Host " You can launch NovaVPN from your Start Menu." -ForegroundColor Green
