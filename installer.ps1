# طراح و برنامه نویس - Autorun Installer
# طراح و برنامه نویس: مهندس مهدی دهقانی - 09306842424
# This script shows a menu of 30 GitHub programs. It installs only what you pick.

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Apps = @(
    @{ Id = 1;  Name = "rea (مهندسی معکوس)";              Repo = "morluto/rea";                                Winget = "" },
    @{ Id = 2;  Name = "openclaw (دستیار هوش مصنوعی)";      Repo = "openclaw/openclaw";                          Winget = "" },
    @{ Id = 3;  Name = "hermes-agent (عامل هوش مصنوعی)";    Repo = "NousResearch/hermes-agent";                  Winget = "" },
    @{ Id = 4;  Name = "opencode (عامل کدنویسی)";           Repo = "anomalyco/opencode";                         Winget = "" },
    @{ Id = 5;  Name = "firecrawl (اتصال به وب)";           Repo = "firecrawl/firecrawl";                        Winget = "" },
    @{ Id = 6;  Name = "yt-dlp (دانلود ویدیو)";             Repo = "yt-dlp/yt-dlp";                              Winget = "yt-dlp.yt-dlp" },
    @{ Id = 7;  Name = "n8n (خودکارسازی گردش کار)";         Repo = "n8n-io/n8n";                                 Winget = "" },
    @{ Id = 8;  Name = "orca (چند ربات هوش مصنوعی)";        Repo = "stablyai/orca";                              Winget = "" },
    @{ Id = 9;  Name = "Microsoft Activation Scripts";      Repo = "massgravel/Microsoft-Activation-Scripts";    Winget = "" },
    @{ Id = 10; Name = "markitdown (تبدیل به Markdown)";    Repo = "microsoft/markitdown";                       Winget = "" },
    @{ Id = 11; Name = "Visual Studio Code";                Repo = "microsoft/vscode";                           Winget = "Microsoft.VisualStudioCode" },
    @{ Id = 12; Name = "Ollama (اجرای مدل زبانی)";          Repo = "ollama/ollama";                              Winget = "Ollama.Ollama" },
    @{ Id = 13; Name = "AutoGPT";                           Repo = "Significant-Gravitas/AutoGPT";               Winget = "" },
    @{ Id = 14; Name = "Clash Verge Rev (پروکسی)";          Repo = "clash-verge-rev/clash-verge-rev";            Winget = "" },
    @{ Id = 15; Name = "Stable Diffusion WebUI";            Repo = "AUTOMATIC1111/stable-diffusion-webui";       Winget = "" },
    @{ Id = 16; Name = "cc-switch (دستیار عامل‌ها)";        Repo = "farion1231/cc-switch";                       Winget = "" },
    @{ Id = 17; Name = "Dify (عامل و RAG)";                 Repo = "langgenius/dify";                            Winget = "" },
    @{ Id = 18; Name = "Open WebUI";                        Repo = "open-webui/open-webui";                      Winget = "" },
    @{ Id = 19; Name = "Claude Code";                       Repo = "anthropics/claude-code";                     Winget = "" },
    @{ Id = 20; Name = "scrcpy (کنترل اندروید)";            Repo = "Genymobile/scrcpy";                          Winget = "Genymobile.scrcpy" },
    @{ Id = 21; Name = "Langflow";                          Repo = "langflow-ai/langflow";                       Winget = "" },
    @{ Id = 22; Name = "MoneyPrinterTurbo (ویدیوی کوتاه)";  Repo = "harry0703/MoneyPrinterTurbo";                Winget = "" },
    @{ Id = 23; Name = "Microsoft PowerToys";               Repo = "microsoft/PowerToys";                        Winget = "Microsoft.PowerToys" },
    @{ Id = 24; Name = "youtube-dl (دانلود ویدیو)";         Repo = "ytdl-org/youtube-dl";                        Winget = "" },
    @{ Id = 25; Name = "llama.cpp";                         Repo = "ggml-org/llama.cpp";                         Winget = "" },
    @{ Id = 26; Name = "Codex (عامل کدنویسی)";              Repo = "openai/codex";                               Winget = "" },
    @{ Id = 27; Name = "Excalidraw (تخته سفید)";            Repo = "excalidraw/excalidraw";                      Winget = "" },
    @{ Id = 28; Name = "RustDesk (کنترل از راه دور)";       Repo = "rustdesk/rustdesk";                          Winget = "RustDesk.RustDesk" },
    @{ Id = 29; Name = "pi (جعبه‌ابزار عامل)";             Repo = "earendil-works/pi";                          Winget = "" },
    @{ Id = 30; Name = "TradingAgents (تحلیل مالی)";        Repo = "TauricResearch/TradingAgents";               Winget = "" }
)

$Here = (Get-Location).Path
$LogFile = Join-Path $Here "install-log.txt"

function Write-Log($text) {
    $line = "[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $text
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

function Show-Header {
    Clear-Host
    Write-Host "==============================================================" -ForegroundColor Cyan
    Write-Host "                  طراح و برنامه نویس" -ForegroundColor Yellow
    Write-Host "        مهندس مهدی دهقانی  |  تماس: 09306842424" -ForegroundColor Yellow
    Write-Host "==============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Show-Menu {
    Show-Header
    foreach ($a in $Apps) {
        $num = "{0,2}" -f $a.Id
        Write-Host ("  [{0}] {1}  ({2})" -f $num, $a.Name, $a.Repo)
    }
    Write-Host ""
    Write-Host "  [0] خروج" -ForegroundColor DarkGray
    Write-Host ""
}

function Get-WindowsAsset($release) {
    foreach ($asset in $release.assets) {
        $n = $asset.name.ToLower()
        if ($n -match "\.(exe|msi)$" -and $n -match "win|windows|x64|amd64" -and $n -notmatch "arm64|portable|debug|symbols") {
            return $asset
        }
    }
    return $null
}

function Install-One($app) {
    Write-Host ""
    Write-Host ("-- نصب: {0} ({1})" -f $app.Name, $app.Repo) -ForegroundColor Cyan

    if ($app.Winget -ne "") {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            Write-Host ("   نصب با winget: {0}" -f $app.Winget) -ForegroundColor Green
            Write-Log ("winget start: {0}" -f $app.Winget)
            winget install --id $app.Winget -e --silent --accept-package-agreements --accept-source-agreements
            Write-Log ("winget exit: {0}" -f $LASTEXITCODE)
            if ($LASTEXITCODE -eq 0) {
                Write-Host "   نصب تمام شد." -ForegroundColor Green
                return
            }
            Write-Host "   winget موفق نبود. سراغ صفحه انتشارها می‌رویم." -ForegroundColor Yellow
        } else {
            Write-Host "   winget روی این سیستم نیست." -ForegroundColor Yellow
        }
    }

    $releasesPage = "https://github.com/{0}/releases/latest" -f $app.Repo
    try {
        $api = "https://api.github.com/repos/{0}/releases/latest" -f $app.Repo
        $release = Invoke-RestMethod -Uri $api -Headers @{ "User-Agent" = "tarah-va-barnameh-nevis" } -TimeoutSec 30
        $asset = Get-WindowsAsset $release
        if ($asset) {
            $target = Join-Path $env:USERPROFILE ("Downloads\" + $asset.name)
            Write-Host ("   دانلود {0} ..." -f $asset.name) -ForegroundColor Green
            Write-Log ("download: {0}" -f $asset.browser_download_url)
            Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $target -UseBasicParsing
            Write-Host ("   فایل در {0} ذخیره شد." -f $target)
            if ($asset.name.ToLower().EndsWith(".exe")) {
                $r = Read-Host "   همین حالا نصب‌کننده اجرا شود؟ (y/n)"
                if ($r -eq "y") { Start-Process -FilePath $target }
            } else {
                Write-Host "   فایل msi است. با دوبار کلیک نصب کنید." -ForegroundColor Yellow
            }
            return
        }
        Write-Host "   فایل نصب آماده برای ویندوز پیدا نشد. صفحه انتشارها باز می‌شود." -ForegroundColor Yellow
    } catch {
        Write-Host ("   خطا در خواندن انتشارها: {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    }

    Write-Log ("open releases page: {0}" -f $releasesPage)
    Start-Process $releasesPage
}

if (-not (Test-Path $LogFile)) { New-Item -ItemType File -Path $LogFile | Out-Null }

while ($true) {
    Show-Menu
    $choice = Read-Host "شماره برنامه را بنویسید (چند تا با کاما، مثلا 6,11) یا 0 برای خروج"
    if ($choice -eq "0" -or $choice -eq "") { break }

    foreach ($part in ($choice -split ",")) {
        $n = 0
        if ([int]::TryParse($part.Trim(), [ref]$n)) {
            $app = $Apps | Where-Object { $_.Id -eq $n }
            if ($app) {
                try { Install-One $app }
                catch { Write-Host ("   خطا: {0}" -f $_.Exception.Message) -ForegroundColor Red; Write-Log ("error: {0}" -f $_.Exception.Message) }
            } else {
                Write-Host ("   شماره {0} در فهرست نیست." -f $n) -ForegroundColor Red
            }
        }
    }
    Write-Host ""
    Read-Host "برای برگشت به منو Enter بزنید"
}
