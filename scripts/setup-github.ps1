[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[^/]+/[^/]+$')]
    [string]$Repo,

    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding  = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding           = $utf8NoBom

$RootDir = Split-Path -Parent $PSScriptRoot
$LabelsPath = Join-Path $RootDir 'config\labels.json'
$MilestonesPath = Join-Path $RootDir 'config\milestones.json'
$IssuesDir = Join-Path $RootDir 'issues'

if (-not $DryRun) {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        throw "Không tìm thấy GitHub CLI ('gh'). Vui lòng cài đặt gh và chạy 'gh auth login' trước."
    }
    gh auth status | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "GitHub CLI chưa đăng nhập. Vui lòng chạy 'gh auth login'."
    }
}

Write-Host "=== Khởi tạo GitHub RM cho repo: $Repo (DryRun: $DryRun) ===" -ForegroundColor Cyan

# 1. Tạo 21 Labels từ config/labels.json
$labels = Get-Content -Path $LabelsPath -Raw -Encoding UTF8 | ConvertFrom-Json
Write-Host "`n[1/3] Tạo $($labels.Count) labels..." -ForegroundColor Yellow
foreach ($label in $labels) {
    if ($DryRun) {
        Write-Host "  [DRY-RUN] gh label create `"$($label.name)`" --repo $Repo --color `"$($label.color)`" --description `"$($label.description)`" --force"
    }
    else {
        gh label create $label.name --repo $Repo --color $label.color --description $label.description --force
        if ($LASTEXITCODE -ne 0) {
            throw "Lỗi khi tạo label '$($label.name)'."
        }
    }
}

# 2. Tạo 3 Milestones từ config/milestones.json
$milestones = Get-Content -Path $MilestonesPath -Raw -Encoding UTF8 | ConvertFrom-Json
Write-Host "`n[2/3] Tạo $($milestones.Count) milestones..." -ForegroundColor Yellow
$existingMilestones = @()
if (-not $DryRun) {
    $existingRaw = gh api "repos/$Repo/milestones?state=all&per_page=100"
    if ($LASTEXITCODE -eq 0 -and $existingRaw) {
        $existingMilestones = ($existingRaw | ConvertFrom-Json) | ForEach-Object { $_.title }
    }
}

foreach ($ms in $milestones) {
    if ($DryRun) {
        Write-Host "  [DRY-RUN] gh api repos/$Repo/milestones -X POST -f title=`"$($ms.title)`" -f description=`"$($ms.description)`""
    }
    elseif ($existingMilestones -contains $ms.title) {
        Write-Host "  [SKIP] Milestone '$($ms.title)' đã tồn tại." -ForegroundColor DarkGray
    }
    else {
        gh api "repos/$Repo/milestones" -X POST -f "title=$($ms.title)" -f "description=$($ms.description)" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Lỗi khi tạo milestone '$($ms.title)'."
        }
        Write-Host "  [OK] Đã tạo milestone '$($ms.title)'."
    }
}

# 3. Tạo 10 Issues theo đúng thứ tự #1 -> #10 từ issues/*.md
function Parse-IssueMarkdown {
    param([string]$FilePath)

    $raw = Get-Content -Path $FilePath -Raw -Encoding UTF8
    if ($raw -notmatch '(?s)^---\r?\n(.*?)\r?\n---\r?\n(.*)$') {
        throw "File '$FilePath' thiếu YAML frontmatter hợp lệ."
    }
    $frontmatter = $Matches[1]
    $body = $Matches[2].Trim()

    $title = ''
    $milestone = ''
    $labelsList = @()

    if ($frontmatter -match '(?m)^title:\s*"(.*)"\s*$') {
        $title = $Matches[1]
    }
    if ($frontmatter -match '(?m)^milestone:\s*"(.*)"\s*$') {
        $milestone = $Matches[1]
    }
    if ($frontmatter -match '(?m)^labels:\s*\[(.*)\]\s*$') {
        $rawItems = $Matches[1] -split ','
        foreach ($item in $rawItems) {
            $cleaned = $item.Trim().Trim('"').Trim("'")
            if ($cleaned) {
                $labelsList += $cleaned
            }
        }
    }

    return [PSCustomObject]@{
        Title     = $title
        Milestone = $milestone
        Labels    = $labelsList
        Body      = $body
    }
}

$issueFiles = Get-ChildItem -Path $IssuesDir -Filter '*.md' | Sort-Object Name
Write-Host "`n[3/3] Tạo $($issueFiles.Count) issues..." -ForegroundColor Yellow

foreach ($file in $issueFiles) {
    $parsed = Parse-IssueMarkdown -FilePath $file.FullName
    if (-not $parsed.Title) {
        throw "Không đọc được title từ '$($file.Name)'."
    }

    $ghArgs = @('issue', 'create', '--repo', $Repo, '--title', $parsed.Title, '--body', $parsed.Body)
    if ($parsed.Milestone) {
        $ghArgs += @('--milestone', $parsed.Milestone)
    }
    foreach ($lbl in $parsed.Labels) {
        $ghArgs += @('--label', $lbl)
    }

    if ($DryRun) {
        $lblText = ($parsed.Labels -join ', ')
        Write-Host "  [DRY-RUN] $($file.Name) -> Title=`"$($parsed.Title)`" | Milestone=`"$($parsed.Milestone)`" | Labels=[$lblText]"
    }
    else {
        $tempBodyFile = [System.IO.Path]::GetTempFileName()
        try {
            [System.IO.File]::WriteAllText($tempBodyFile, $parsed.Body, $utf8NoBom)
            $realArgs = @('issue', 'create', '--repo', $Repo, '--title', $parsed.Title, '--body-file', $tempBodyFile)
            if ($parsed.Milestone) {
                $realArgs += @('--milestone', $parsed.Milestone)
            }
            foreach ($lbl in $parsed.Labels) {
                $realArgs += @('--label', $lbl)
            }
            $createdUrl = & gh @realArgs
            if ($LASTEXITCODE -ne 0) {
                throw "Lỗi khi tạo issue từ '$($file.Name)'."
            }
            Write-Host "  [OK] $($file.Name) -> $createdUrl"
        }
        finally {
            Remove-Item -Path $tempBodyFile -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "`nHoàn tất thiết lập GitHub RM cho $Repo!" -ForegroundColor Green
