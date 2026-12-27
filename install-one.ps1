param(
    [int]$Id = 0,
    [switch]$NoPause
)

$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$Here = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($Here)) { $Here = (Get-Location).Path }

$DataPath = Join-Path $Here "data.json"
$Data = Get-Content -Raw -Encoding UTF8 -Path $DataPath | ConvertFrom-Json

$Owner  = [string]$Data.owner
$Title  = [string]$Data.title
$Credit = [string]$Data.credit
$Phone  = [string]$Data.phone
$Apps   = @($Data.apps)

$LogFile = Join-Path $Here "install-log.txt"

function Write-Log {
    param([string]$Text)
    $line = "[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Text
    try { Add-Content -Path $LogFile -Value $line -Encoding UTF8 } catch { }
}

function Get-WindowsAsset {
    param($Assets)
    $best = $null
    $bestScore = -100
    foreach ($a in $Assets) {
        $n = [string]$a.name
        $l = $n.ToLower()
        if ($l -notmatch "\.(exe|msi)$") { continue }
        if ($l -match "arm64|aarch64|ia32|win32|debug|symbols|\.pdb") { continue }
        if ($l -match "x86([^_]|$)") { continue }
        $score = 0
        if ($l -match "x64|amd64|win64|windows") { $score += 2 }
        if ($l -match "setup|installer|install") { $score += 1 }
        if ($l -match "portable") { $score -= 1 }
        if ($score -gt $bestScore) { $best = $a; $bestScore = $score }
    }
    return $best
}

function Install-App {
    param($App)

    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host ("  {0}: {1}" -f $Title, $App.name) -ForegroundColor Yellow
    Write-Host ("  {0}  |  {1}" -f $Credit, $Phone) -ForegroundColor DarkGray
    Write-Host ("  Main repo: {0}" -f $App.repo) -ForegroundColor DarkGray
    Write-Host ("  Fork: https://github.com/{0}/{1}" -f $Owner, $App.key) -ForegroundColor DarkGray
    Write-Host "================================================================" -ForegroundColor Cyan

    if ($App.winget -ne "") {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            Write-Host ("  Install with winget: {0}" -f $App.winget) -ForegroundColor Green
            Write-Log ("winget start: {0}" -f $App.winget)
            & winget install --id $App.winget --exact --silent --accept-package-agreements --accept-source-agreements
            $code = $LASTEXITCODE
            Write-Log ("winget exit: {0}" -f $code)
            if ($code -eq 0) {
                Write-Host "  Install finished." -ForegroundColor Green
                return
            }
            Write-Host "  winget failed. Trying GitHub releases." -ForegroundColor Yellow
        } else {
            Write-Host "  winget is not installed on this system." -ForegroundColor Yellow
        }
    }

    $api = "https://api.github.com/repos/{0}/releases/latest" -f $App.repo
    $page = "https://github.com/{0}/releases" -f $App.repo
    try {
        $headers = @{ "User-Agent" = "tarah-va-barnameh-nevis"; "Accept" = "application/vnd.github+json" }
        $release = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 30
        $asset = Get-WindowsAsset $release.assets
        if ($asset) {
            $dir = Join-Path $env:USERPROFILE "Downloads"
            if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
            $target = Join-Path $dir $asset.name
            Write-Host ("  Downloading {0} ..." -f $asset.name) -ForegroundColor Green
            Write-Log ("download: {0}" -f $asset.browser_download_url)
            $old = $ProgressPreference
            $ProgressPreference = "SilentlyContinue"
            Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $target -UseBasicParsing -TimeoutSec 1200
            $ProgressPreference = $old
            Write-Host ("  Saved to: {0}" -f $target) -ForegroundColor Green
            Write-Log ("saved: {0}" -f $target)
            if ($asset.name.ToLower().EndsWith(".msi")) {
                Write-Host "  Starting the MSI installer..." -ForegroundColor Green
                Start-Process -FilePath "msiexec.exe" -ArgumentList ("/i `"{0}`"" -f $target)
            } else {
                Write-Host "  Starting the installer..." -ForegroundColor Green
                Start-Process -FilePath $target
            }
            Write-Host "  Complete the installation in the window that opened." -ForegroundColor Green
            return
        }
        Write-Host "  No Windows installer file found. Opening the releases page." -ForegroundColor Yellow
    } catch {
        Write-Host ("  Error: {0}" -f $_.Exception.Message) -ForegroundColor Red
        Write-Log ("error: {0}" -f $_.Exception.Message)
    }

    Write-Log ("open releases page: {0}" -f $page)
    Start-Process $page
}

if (-not (Test-Path $LogFile)) { New-Item -ItemType File -Path $LogFile | Out-Null }

if ($Id -le 0) {
    Write-Host ""
    Write-Host ("  {0}  |  {1}  |  {2}" -f $Title, $Credit, $Phone) -ForegroundColor Yellow
    Write-Host "  Enter an app number. List:" -ForegroundColor Cyan
    foreach ($a in $Apps) {
        Write-Host ("  [{0,2}] {1}  ({2})" -f $a.id, $a.name, $a.repo)
    }
    $in = Read-Host "  App number"
    $n = 0
    if ([int]::TryParse($in.Trim(), [ref]$n)) { $Id = $n }
}

$app = $Apps | Where-Object { [int]$_.id -eq $Id } | Select-Object -First 1
if (-not $app) {
    Write-Host ("  App number {0} is not in the list." -f $Id) -ForegroundColor Red
} else {
    try { Install-App $app }
    catch {
        Write-Host ("  Error: {0}" -f $_.Exception.Message) -ForegroundColor Red
        Write-Log ("error: {0}" -f $_.Exception.Message)
    }
}

if (-not $NoPause) {
    Write-Host ""
    Read-Host "  Press Enter to close" | Out-Null
}
