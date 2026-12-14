<#
.SYNOPSIS
    LLM Wiki + Obsidian + Quartz v4 本地審查腳本（純 Windows PowerShell 5.1）
.DESCRIPTION
    掃描 content/（自動排除 raw/、templates/、.obsidian/）並執行 5 大健康檢查：
    1. Frontmatter 必填欄位檢查（title, date, tags, type）
    2. Wikilink 斷鏈、裸別名與跨目錄重複檔名檢查（自動忽略程式碼區塊）
    3. 跨界與草稿引用檢查（阻擋已發佈頁面引用 raw/、raw/assets/ 或 draft: true）
    4. 首頁索引（index.md）完整性檢查（僅針對已發佈文章/概念頁）
    5. 英文小寫 kebab-case 命名規範、孤兒頁、標籤規範與草稿總覽
.PARAMETER ContentDir
    要掃描的 content 目錄路徑，預設為專案根目錄下的 content/。
#>
param(
    [string]$ContentDir = (Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) "content")
)

$ErrorActionPreference = "Stop"
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

if (-not (Test-Path -LiteralPath $ContentDir)) {
    Write-Error "找不到內容目錄：$ContentDir"
    exit 1
}

$contentRoot = (Resolve-Path -LiteralPath $ContentDir).Path.TrimEnd('\', '/')
$utf8 = [System.Text.Encoding]::UTF8
$excludedTopDirs = @("raw", "templates", ".obsidian")

function Get-RelativeUnixPath {
    param([string]$BasePath, [string]$FullPath)
    $rel = $FullPath.Substring($BasePath.Length).TrimStart('\', '/')
    return ($rel -replace '\\', '/')
}

function Is-ExcludedPath {
    param([string]$RelUnixPath)
    $firstSegment = ($RelUnixPath -split '/')[0]
    return ($excludedTopDirs -contains $firstSegment)
}

function Parse-Frontmatter {
    param([string]$RawText)

    $result = @{
        HasFrontmatter = $false
        Body           = $RawText
        Title          = $null
        Date           = $null
        Type           = $null
        Draft          = $false
        Tags           = @()
        Aliases        = @()
    }

    $normalized = $RawText -replace "`r`n", "`n" -replace "`r", "`n"
    if ($normalized -notmatch "(?s)\A---\n(.*?)\n---(?:\n|\z)") {
        return $result
    }

    $result.HasFrontmatter = $true
    $yamlBlock = $Matches[1]
    $result.Body = $normalized.Substring($Matches[0].Length)

    $lines = $yamlBlock -split "`n"
    $currentListKey = $null

    foreach ($line in $lines) {
        if ($line -match '^\s*$' -or $line -match '^\s*#') {
            continue
        }

        if ($currentListKey -and ($line -match '^\s*-\s+(.+)$')) {
            $item = $Matches[1].Trim()
            # Strip trailing inline comment outside quotes
            if ($item -match '^"([^"]*)"') {
                $item = $Matches[1]
            } elseif ($item -match "^'([^']*)'") {
                $item = $Matches[1]
            } else {
                $item = ($item -replace '\s+#.*$', '').Trim()
            }
            if ($item -ne "") {
                if ($currentListKey -eq "tags") { $result.Tags += $item }
                elseif ($currentListKey -eq "aliases") { $result.Aliases += $item }
            }
            continue
        }

        $currentListKey = $null

        if ($line -match '^\s*([a-zA-Z0-9_-]+)\s*:\s*(.*)$') {
            $key = $Matches[1].ToLowerInvariant()
            $val = $Matches[2].Trim()

            if ($key -eq "tags" -or $key -eq "aliases") {
                if ($val -eq "" -or $val -match '^#') {
                    $currentListKey = $key
                } elseif ($val -match '^\[(.*)\]') {
                    $inner = $Matches[1].Trim()
                    if ($inner -ne "") {
                        foreach ($part in ($inner -split ',')) {
                            $clean = $part.Trim().Trim('"').Trim("'")
                            if ($clean -ne "") {
                                if ($key -eq "tags") { $result.Tags += $clean }
                                else { $result.Aliases += $clean }
                            }
                        }
                    }
                }
                continue
            }

            # Strip inline comments if not quoted
            if ($val -match '^"([^"]*)"') {
                $val = $Matches[1]
            } elseif ($val -match "^'([^']*)'") {
                $val = $Matches[1]
            } else {
                $val = ($val -replace '\s+#.*$', '').Trim()
            }

            switch ($key) {
                "title" { if ($val -ne "") { $result.Title = $val } }
                "date"  { if ($val -ne "") { $result.Date = $val } }
                "type"  { if ($val -ne "") { $result.Type = $val.ToLowerInvariant() } }
                "draft" { $result.Draft = ($val.ToLowerInvariant() -eq "true") }
            }
        }
    }

    return $result
}

function Strip-CodeBlocks {
    param([string]$Body)
    # Remove fenced code blocks (```...``` or ~~~...~~~)
    $noFenced = [regex]::Replace($Body, '(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$', '')
    # Remove inline code spans (`...`)
    $noInline = [regex]::Replace($noFenced, '`[^`\r\n]+`', '')
    return $noInline
}

$errorsList = New-Object System.Collections.Generic.List[string]
$warningsList = New-Object System.Collections.Generic.List[string]

# Collect all non-excluded Markdown files and Asset files
$allFiles = Get-ChildItem -LiteralPath $contentRoot -Recurse -File
$mdFiles = @()
$assetByRel = @{}
$assetByName = @{}

foreach ($f in $allFiles) {
    $rel = Get-RelativeUnixPath -BasePath $contentRoot -FullPath $f.FullName
    if (Is-ExcludedPath -RelUnixPath $rel) {
        continue
    }
    if ($f.Extension.ToLowerInvariant() -eq ".md") {
        $mdFiles += [PSCustomObject]@{
            FullPath = $f.FullName
            RelPath  = $rel
            BaseName = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
            FileName = $f.Name
            RelNoExt = ($rel -replace '\.md$', '')
        }
    } else {
        $assetByRel[$rel.ToLowerInvariant()] = $rel
        $fnameLower = $f.Name.ToLowerInvariant()
        if (-not $assetByName.ContainsKey($fnameLower)) {
            $assetByName[$fnameLower] = @()
        }
        $assetByName[$fnameLower] += $rel
    }
}

# Build lookup tables for Markdown pages
$pagesByRelNoExt = @{}
$pagesByBaseName = @{}
$aliasToSlugs = @{}
$parsedPages = @()
$tagCounts = @{}

foreach ($m in $mdFiles) {
    $raw = [System.IO.File]::ReadAllText($m.FullPath, $utf8)
    $fm = Parse-Frontmatter -RawText $raw
    $page = [PSCustomObject]@{
        FullPath       = $m.FullPath
        RelPath        = $m.RelPath
        RelNoExt       = $m.RelNoExt
        BaseName       = $m.BaseName
        FileName       = $m.FileName
        HasFrontmatter = $fm.HasFrontmatter
        Title          = $fm.Title
        Date           = $fm.Date
        Type           = $fm.Type
        Draft          = $fm.Draft
        Tags           = $fm.Tags
        Aliases        = $fm.Aliases
        Body           = $fm.Body
    }
    $parsedPages += $page
    $pagesByRelNoExt[$m.RelNoExt.ToLowerInvariant()] = $page

    $baseLower = $m.BaseName.ToLowerInvariant()
    if (-not $pagesByBaseName.ContainsKey($baseLower)) {
        $pagesByBaseName[$baseLower] = @()
    }
    $pagesByBaseName[$baseLower] += $page

    foreach ($al in $page.Aliases) {
        $alKey = $al.Trim().ToLowerInvariant()
        if ($alKey -ne "") {
            if (-not $aliasToSlugs.ContainsKey($alKey)) {
                $aliasToSlugs[$alKey] = @()
            }
            $aliasToSlugs[$alKey] += $page.BaseName
        }
    }

    foreach ($t in $page.Tags) {
        if (-not $tagCounts.ContainsKey($t)) {
            $tagCounts[$t] = 0
        }
        $tagCounts[$t]++
    }
}

# Check 2c: Duplicate Markdown basenames across folders (breaks shortest wikilink uniqueness)
foreach ($kv in $pagesByBaseName.GetEnumerator()) {
    if ($kv.Value.Count -gt 1) {
        $paths = ($kv.Value | ForEach-Object { $_.RelPath }) -join ", "
        $errorsList.Add("[重複檔名] 發現多個同名檔案 '$($kv.Key).md'（會造成 shortest wikilink 歧義）：$paths")
    }
}

$inboundCounts = @{}
foreach ($p in $parsedPages) {
    $inboundCounts[$p.RelNoExt.ToLowerInvariant()] = 0
}
$indexedTargets = New-Object System.Collections.Generic.HashSet[string]

$kebabFileRegex = '^[a-z0-9]+(-[a-z0-9]+)*\.md$'
$kebabTagRegex  = '^[a-z0-9]+(-[a-z0-9]+)*(\/[a-z0-9]+(-[a-z0-9]+)*)?$'

foreach ($p in $parsedPages) {
    $isArticleOrWiki = ($p.RelPath -match '^(articles|wiki)/')

    # Check 1: Frontmatter & required fields
    if (-not $p.HasFrontmatter) {
        $errorsList.Add("[Frontmatter] $($p.RelPath)：缺少 YAML frontmatter")
    } else {
        $missing = @()
        if (-not $p.Title) { $missing += "title" }
        if (-not $p.Date)  { $missing += "date" }
        if (-not $p.Type)  { $missing += "type" }
        if ($p.Tags.Count -eq 0) { $missing += "tags" }
        if ($missing.Count -gt 0) {
            $errorsList.Add("[Frontmatter] $($p.RelPath)：缺少必填欄位 ($($missing -join ', '))")
        }
    }

    # Check 5a: Canonical English lowercase kebab-case filename for articles/ and wiki/
    if ($isArticleOrWiki -and ($p.FileName -cnotmatch $kebabFileRegex)) {
        $warningsList.Add("[命名規範] $($p.RelPath)：檔名不符合英文小寫 kebab-case（範例：my-topic-slug.md）")
    }

    # Check 5b: Tag format check (lowercase kebab-case, max 2 levels)
    foreach ($tag in $p.Tags) {
        if ($tag -cnotmatch $kebabTagRegex) {
            $warningsList.Add("[標籤規範] $($p.RelPath)：標籤 '$tag' 不符合小寫 kebab-case（範例：devops/ci-cd）")
        }
    }

    # Check 2 & 3: Wikilink parsing (strip code blocks first)
    $cleanBody = Strip-CodeBlocks -Body $p.Body
    $matches = [regex]::Matches($cleanBody, '(!)?\[\[([^\]]+)\]\]')

    foreach ($mt in $matches) {
        $isEmbed = ($mt.Groups[1].Value -eq "!")
        $rawInner = $mt.Groups[2].Value.Trim()

        # Split alias/width pipe
        $targetPart = ($rawInner -split '\|', 2)[0].Trim()
        # Split heading/block anchor
        $targetNoAnchor = ($targetPart -split '#', 2)[0].Trim()
        if ($targetNoAnchor -eq "") {
            # Same-page heading link [[#heading]]
            continue
        }

        $targetNorm = ($targetNoAnchor -replace '\\', '/').TrimStart('./')
        $targetNoMd = ($targetNorm -replace '\.md$', '')
        $targetLower = $targetNoMd.ToLowerInvariant()
        $targetNormLower = $targetNorm.ToLowerInvariant()

        # Check 3a: Cross-boundary link into raw/ or raw/assets/
        if ($targetNormLower -match '^raw(/|$)' -or $targetNormLower -match '(^|/)raw/assets/') {
            if (-not $p.Draft) {
                $errorsList.Add("[跨界引用] $($p.RelPath)：已發佈文章禁止引用私密目錄 '[[$rawInner]]'")
            } else {
                $warningsList.Add("[草稿引用] $($p.RelPath)：草稿尚引用私密目錄 '[[$rawInner]]'，發佈前請遷移至 content/assets/")
            }
            continue
        }

        # Check if target resolves to an asset
        if ($assetByRel.ContainsKey($targetNormLower) -or $assetByName.ContainsKey($targetNormLower)) {
            continue
        }

        # Resolve target against Markdown pages (exact relative path or basename)
        $resolvedPage = $null
        if ($pagesByRelNoExt.ContainsKey($targetLower)) {
            $resolvedPage = $pagesByRelNoExt[$targetLower]
        } elseif ($pagesByBaseName.ContainsKey($targetLower)) {
            $resolvedPage = $pagesByBaseName[$targetLower][0]
        }

        if ($null -ne $resolvedPage) {
            $resolvedKey = $resolvedPage.RelNoExt.ToLowerInvariant()
            if ($resolvedKey -ne $p.RelNoExt.ToLowerInvariant()) {
                $inboundCounts[$resolvedKey] = $inboundCounts[$resolvedKey] + 1
            }
            if ($p.RelPath.ToLowerInvariant() -eq "index.md") {
                [void]$indexedTargets.Add($resolvedKey)
            }

            # Check 3b: Published page linking to draft:true page
            if ((-not $p.Draft) -and $resolvedPage.Draft) {
                $errorsList.Add("[草稿引用] $($p.RelPath)：已發佈文章不可連結到草稿頁 '[[$rawInner]]'（$($resolvedPage.RelPath) 為 draft: true）")
            }
            continue
        }

        # Check 2b: Bare alias detection (native Obsidian does not resolve bare [[alias]])
        if ((-not $isEmbed) -and $aliasToSlugs.ContainsKey($targetLower)) {
            $suggestedSlug = $aliasToSlugs[$targetLower][0]
            $errorsList.Add("[裸別名錯誤] $($p.RelPath)：原生 Obsidian 無法解析裸別名 '[[$rawInner]]'，請改寫為 '[[$suggestedSlug|$targetNoAnchor]]'")
            continue
        }

        # Check 2a: Broken wikilink
        $errorsList.Add("[斷鏈錯誤] $($p.RelPath)：找不到目標 '[[$rawInner]]'")
    }
}

# Check 4 & 5c: Index completeness and Orphan pages (published articles/ & wiki/ only)
$draftPages = @()
foreach ($p in $parsedPages) {
    if ($p.Draft) {
        $draftPages += $p
        continue
    }

    $isArticleOrWiki = ($p.RelPath -match '^(articles|wiki)/')
    if (-not $isArticleOrWiki) {
        continue
    }

    $key = $p.RelNoExt.ToLowerInvariant()
    if (-not $indexedTargets.Contains($key)) {
        $warningsList.Add("[索引遺漏] $($p.RelPath)：已發佈頁面尚未被 content/index.md 收錄連結")
    }
    if ($inboundCounts[$key] -eq 0) {
        $warningsList.Add("[孤兒頁面] $($p.RelPath)：目前沒有任何其他頁面連結至此頁")
    }
}

# Output structured report
Write-Host "========================================"
Write-Host " LLM Wiki 本地審查報告 ($contentRoot)"
Write-Host "========================================"

Write-Host "`n[ERRORS] 阻斷型錯誤 ($($errorsList.Count))"
if ($errorsList.Count -eq 0) {
    Write-Host "  (無)"
} else {
    foreach ($e in $errorsList) {
        Write-Host "  - $e" -ForegroundColor Red
    }
}

Write-Host "`n[WARNINGS] 建議修正項目 ($($warningsList.Count))"
if ($warningsList.Count -eq 0) {
    Write-Host "  (無)"
} else {
    foreach ($w in $warningsList) {
        Write-Host "  - $w" -ForegroundColor Yellow
    }
}

Write-Host "`n[DRAFTS] 目前草稿清單 ($($draftPages.Count))"
if ($draftPages.Count -eq 0) {
    Write-Host "  (無)"
} else {
    foreach ($d in $draftPages) {
        Write-Host "  - $($d.RelPath) ($($d.Title))"
    }
}

Write-Host "`n[TAGS] 全站標籤統計 ($($tagCounts.Count))"
if ($tagCounts.Count -eq 0) {
    Write-Host "  (無)"
} else {
    foreach ($tk in ($tagCounts.Keys | Sort-Object)) {
        Write-Host "  - #$tk ($($tagCounts[$tk]))"
    }
}

Write-Host "`n[SUMMARY] Pages: $($parsedPages.Count) | Drafts: $($draftPages.Count) | Errors: $($errorsList.Count) | Warnings: $($warningsList.Count)"

if ($errorsList.Count -gt 0) {
    exit 1
}
exit 0
