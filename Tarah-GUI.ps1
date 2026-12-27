$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

try {
    [System.Windows.Forms.Application]::EnableVisualStyles()
    [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
} catch { }

try {
    $Here = $PSScriptRoot
    if ([string]::IsNullOrWhiteSpace($Here)) { $Here = (Get-Location).Path }

    $Data = Get-Content -Raw -Encoding UTF8 -Path (Join-Path $Here "data.json") | ConvertFrom-Json

    $script:Here = $Here
    $script:Title = [string]$Data.title
    $script:Credit = [string]$Data.credit
    $script:Phone = [string]$Data.phone
    $script:Owner = [string]$Data.owner
    $script:Apps = @($Data.apps)
    $script:InstallerPath = Join-Path $Here "install-one.ps1"
    $script:Cards = New-Object System.Collections.ArrayList

    $Bg       = [System.Drawing.Color]::FromArgb(11, 15, 25)
    $CardBg   = [System.Drawing.Color]::FromArgb(22, 30, 46)
    $Accent   = [System.Drawing.Color]::FromArgb(52, 211, 153)
    $Accent2  = [System.Drawing.Color]::FromArgb(56, 189, 248)
    $TextMain = [System.Drawing.Color]::FromArgb(241, 245, 249)
    $TextDim  = [System.Drawing.Color]::FromArgb(148, 163, 184)
    $BtnBg    = [System.Drawing.Color]::FromArgb(35, 46, 68)

    $script:AppById = @{}
    foreach ($a in $script:Apps) { $script:AppById[[int]$a.id] = $a }

    $form = New-Object System.Windows.Forms.Form
    $form.Text = ("{0}  |  {1}  |  {2}" -f $script:Title, $script:Credit, $script:Phone)
    $form.Size = New-Object System.Drawing.Size(1220, 840)
    $form.MinimumSize = New-Object System.Drawing.Size(940, 620)
    $form.StartPosition = "CenterScreen"
    $form.BackColor = $Bg
    $form.ForeColor = $TextMain
    $form.Font = New-Object System.Drawing.Font("Tahoma", 9)
    $form.RightToLeft = [System.Windows.Forms.RightToLeft]::Yes

    # ---------- top panel ----------
    $top = New-Object System.Windows.Forms.Panel
    $top.Dock = "Top"
    $top.Height = 150
    $top.BackColor = [System.Drawing.Color]::FromArgb(16, 22, 36)
    $script:top = $top

    $script:lblTitle = New-Object System.Windows.Forms.Label
    $script:lblTitle.Text = $script:Title
    $script:lblTitle.Font = New-Object System.Drawing.Font("Tahoma", 22, [System.Drawing.FontStyle]::Bold)
    $script:lblTitle.ForeColor = $Accent
    $script:lblTitle.AutoSize = $true
    $script:lblTitle.Anchor = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right)

    $script:lblSub = New-Object System.Windows.Forms.Label
    $script:lblSub.Text = ("{0}  |  تماس: {1}  |  {2} برنامه پرستاره گیتهاب" -f $script:Credit, $script:Phone, $script:Apps.Count)
    $script:lblSub.Font = New-Object System.Drawing.Font("Tahoma", 10)
    $script:lblSub.ForeColor = $TextDim
    $script:lblSub.AutoSize = $true
    $script:lblSub.Anchor = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right)

    $script:lblSearch = New-Object System.Windows.Forms.Label
    $script:lblSearch.Text = "جستجو:"
    $script:lblSearch.AutoSize = $true
    $script:lblSearch.Font = New-Object System.Drawing.Font("Tahoma", 10)
    $script:lblSearch.ForeColor = $TextMain
    $script:lblSearch.Anchor = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right)

    $script:tbSearch = New-Object System.Windows.Forms.TextBox
    $script:tbSearch.Width = 300
    $script:tbSearch.Height = 26
    $script:tbSearch.Font = New-Object System.Drawing.Font("Tahoma", 10)
    $script:tbSearch.Anchor = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right)
    $script:tbSearch.Add_TextChanged({
        param($sender, $e)
        $q = $sender.Text.Trim().ToLower()
        $shown = 0
        foreach ($c in $script:Cards) {
            $ok = ($q -eq "") -or ($c.Text.ToLower().Contains($q))
            $c.Panel.Visible = $ok
            if ($ok) { $shown++ }
        }
        $script:lblCount.Text = ("{0} {1}" -f $shown, $Data.strings.count)
    })

    $script:lblCount = New-Object System.Windows.Forms.Label
    $script:lblCount.Text = ("{0} {1}" -f $script:Apps.Count, $Data.strings.count)
    $script:lblCount.AutoSize = $true
    $script:lblCount.Font = New-Object System.Drawing.Font("Tahoma", 10, [System.Drawing.FontStyle]::Bold)
    $script:lblCount.ForeColor = $Accent
    $script:lblCount.Anchor = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left)

    $top.Controls.Add($script:lblTitle)
    $top.Controls.Add($script:lblSub)
    $top.Controls.Add($script:lblSearch)
    $top.Controls.Add($script:tbSearch)
    $top.Controls.Add($script:lblCount)

    $top.Add_Resize({
        $w = $script:top.Width
        $script:lblTitle.Location = New-Object System.Drawing.Point([Math]::Max(10, $w - $script:lblTitle.Width - 30), 10)
        $script:lblSub.Location = New-Object System.Drawing.Point([Math]::Max(10, $w - $script:lblSub.Width - 32), 64)
        $script:lblSearch.Location = New-Object System.Drawing.Point([Math]::Max(10, $w - $script:lblSearch.Width - 30), 112)
        $script:tbSearch.Location = New-Object System.Drawing.Point([Math]::Max(10, $w - $script:lblSearch.Width - 40 - $script:tbSearch.Width), 108)
        $script:lblCount.Location = New-Object System.Drawing.Point(30, 112)
    })

    # ---------- flow panel ----------
    $flow = New-Object System.Windows.Forms.FlowLayoutPanel
    $flow.Dock = "Fill"
    $flow.AutoScroll = $true
    $flow.WrapContents = $true
    $flow.Padding = New-Object System.Windows.Forms.Padding(16)
    $flow.BackColor = $Bg
    $script:flow = $flow

    # ---------- footer ----------
    $footer = New-Object System.Windows.Forms.Panel
    $footer.Dock = "Bottom"
    $footer.Height = 38
    $footer.BackColor = [System.Drawing.Color]::FromArgb(16, 22, 36)

    $script:lblStatus = New-Object System.Windows.Forms.Label
    $script:lblStatus.Text = $Data.strings.ready
    $script:lblStatus.Dock = "Fill"
    $script:lblStatus.TextAlign = [System.Windows.Forms.ContentAlignment]::MiddleLeft
    $script:lblStatus.Padding = New-Object System.Windows.Forms.Padding(24, 0, 24, 0)
    $script:lblStatus.ForeColor = $TextMain
    $footer.Controls.Add($script:lblStatus)

    # ---------- handlers ----------
    $InstallHandler = {
        param($sender, $e)
        $id = [int]$sender.Tag
        $app = $script:AppById[$id]
        try {
            $argLine = "-NoProfile -ExecutionPolicy Bypass -File `"{0}`" -Id {1}" -f $script:InstallerPath, $id
            Start-Process -FilePath "powershell.exe" -ArgumentList $argLine
            $script:lblStatus.Text = ("{0} {1}" -f $Data.strings.started, $app.name)
        } catch {
            [System.Windows.Forms.MessageBox]::Show(("Error: " + $_.Exception.Message), $script:Title) | Out-Null
        }
    }

    $LinkHandler = {
        param($sender, $e)
        $id = [int]$sender.Tag
        $app = $script:AppById[$id]
        $url = "https://github.com/{0}/{1}" -f $script:Owner, $app.key
        try { Start-Process $url } catch { }
    }

    # ---------- build cards ----------
    $CardW = 268
    $CardH = 244

    foreach ($app in $script:Apps) {
        $card = New-Object System.Windows.Forms.Panel
        $card.Size = New-Object System.Drawing.Size($CardW, $CardH)
        $card.Margin = New-Object System.Windows.Forms.Padding(9)
        $card.BackColor = $CardBg
        $card.Tag = [int]$app.id

        $pic = New-Object System.Windows.Forms.PictureBox
        $pic.Size = New-Object System.Drawing.Size(($CardW - 20), 118)
        $pic.Location = New-Object System.Drawing.Point(10, 10)
        $pic.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
        $pic.BackColor = [System.Drawing.Color]::FromArgb(15, 20, 32)
        $imgPath = Join-Path (Join-Path $Here "img") $app.img
        if (Test-Path $imgPath) {
            try {
                $fs = [System.IO.File]::OpenRead($imgPath)
                $pic.Image = [System.Drawing.Image]::FromStream($fs)
                $fs.Close()
            } catch { }
        } else {
            $url = "https://opengraph.githubassets.com/1/{0}" -f $app.repo
            try { $pic.LoadAsync($url) } catch { }
        }

        $name = New-Object System.Windows.Forms.Label
        $name.Text = $app.name
        $name.Font = New-Object System.Drawing.Font("Tahoma", 11, [System.Drawing.FontStyle]::Bold)
        $name.ForeColor = $TextMain
        $name.Location = New-Object System.Drawing.Point(10, 134)
        $name.Size = New-Object System.Drawing.Size(($CardW - 20), 26)
        $name.TextAlign = [System.Windows.Forms.ContentAlignment]::MiddleLeft

        $desc = New-Object System.Windows.Forms.Label
        $desc.Text = $app.desc
        $desc.ForeColor = $TextDim
        $desc.Location = New-Object System.Drawing.Point(10, 160)
        $desc.Size = New-Object System.Drawing.Size(($CardW - 20), 22)
        $desc.TextAlign = [System.Windows.Forms.ContentAlignment]::MiddleLeft

        $forkLbl = New-Object System.Windows.Forms.Label
        $forkLbl.Text = ("{0}/{1}" -f $script:Owner, $app.key)
        $forkLbl.ForeColor = $Accent2
        $forkLbl.Font = New-Object System.Drawing.Font("Tahoma", 8)
        $forkLbl.Location = New-Object System.Drawing.Point(10, 184)
        $forkLbl.Size = New-Object System.Drawing.Size(($CardW - 20), 18)
        $forkLbl.TextAlign = [System.Windows.Forms.ContentAlignment]::MiddleLeft

        $btn = New-Object System.Windows.Forms.Button
        $btn.Text = $Data.strings.install
        $btn.Font = New-Object System.Drawing.Font("Tahoma", 10, [System.Drawing.FontStyle]::Bold)
        $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $btn.FlatAppearance.BorderSize = 0
        $btn.BackColor = $Accent
        $btn.ForeColor = [System.Drawing.Color]::FromArgb(6, 30, 22)
        $btn.Location = New-Object System.Drawing.Point(($CardW - 122), 204)
        $btn.Size = New-Object System.Drawing.Size(112, 32)
        $btn.Tag = [int]$app.id
        $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
        $btn.Add_Click($InstallHandler)

        $lnk = New-Object System.Windows.Forms.Button
        $lnk.Text = $Data.strings.fork
        $lnk.Font = New-Object System.Drawing.Font("Tahoma", 9)
        $lnk.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $lnk.FlatAppearance.BorderSize = 0
        $lnk.BackColor = $BtnBg
        $lnk.ForeColor = $TextMain
        $lnk.Location = New-Object System.Drawing.Point(10, 204)
        $lnk.Size = New-Object System.Drawing.Size(110, 32)
        $lnk.Tag = [int]$app.id
        $lnk.Cursor = [System.Windows.Forms.Cursors]::Hand
        $lnk.Add_Click($LinkHandler)

        $card.Controls.Add($pic)
        $card.Controls.Add($name)
        $card.Controls.Add($desc)
        $card.Controls.Add($forkLbl)
        $card.Controls.Add($btn)
        $card.Controls.Add($lnk)

        $searchKey = ("{0} {1} {2} {3} {4}" -f $app.id, $app.name, $app.desc, $app.repo, $app.key)
        [void]$script:Cards.Add(@{ Panel = $card; Text = $searchKey })
        $flow.Controls.Add($card)
    }

    $form.Controls.Add($flow)
    $form.Controls.Add($footer)
    $form.Controls.Add($top)
    $top.BringToFront()

    [System.Windows.Forms.Application]::Run($form)
} catch {
    try {
        [System.Windows.Forms.MessageBox]::Show(("Error in program:`n" + $_.Exception.Message), "Tarah va Barnameh Nevis") | Out-Null
    } catch { }
}
