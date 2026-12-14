# Automated TDD test suite for scripts/wiki-lint.ps1 (PowerShell 5.1)
$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$lintScript = Join-Path $scriptRoot "wiki-lint.ps1"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$passed = 0
$failed = 0

function Write-Utf8File {
    param(
        [string]$Path,
        [string]$Content
    )
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Invoke-Lint {
    param([string]$ContentDir)
    if (-not (Test-Path $lintScript)) {
        return [PSCustomObject]@{
            ExitCode = 99
            Output   = "MISSING_SCRIPT: $lintScript not found"
        }
    }
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $lintScript -ContentDir $ContentDir 2>&1
    $code = $LASTEXITCODE
    return [PSCustomObject]@{
        ExitCode = $code
        Output   = ($out | Out-String)
    }
}

function Run-TestCase {
    param(
        [string]$Name,
        [scriptblock]$Setup,
        [scriptblock]$Assert
    )
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("wiki-lint-test-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    try {
        & $Setup $tmp
        $res = Invoke-Lint -ContentDir $tmp
        $ok = & $Assert $res
        if ($ok) {
            Write-Host "[PASS] $Name" -ForegroundColor Green
            $script:passed++
        } else {
            Write-Host "[FAIL] $Name" -ForegroundColor Red
            Write-Host "  ExitCode: $($res.ExitCode)"
            Write-Host "  Output:`n$($res.Output)"
            $script:failed++
        }
    } finally {
        if (Test-Path $tmp) {
            Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

# Test 1: Valid vault (UTF-8 no-BOM Chinese, CRLF frontmatter, heading/block/width embeds)
Run-TestCase -Name "1. Valid UTF-8 no-BOM & CRLF vault passes with 0 errors and 0 warnings" -Setup {
    param($dir)
    Write-Utf8File "$dir\assets\diagram.png" "fake-png"
    Write-Utf8File "$dir\index.md" ("---`r`ntitle: `"首頁`"`r`ndate: 2026-12-14`r`ntype: moc`r`ntags:`r`n  - ai/llm-wiki`r`ndraft: false`r`n---`r`n`r`n- [[first-post|第一篇文章]]`r`n- [[llm-wiki|LLM Wiki 概念]]`r`n")
    Write-Utf8File "$dir\articles\first-post.md" ("---`r`ntitle: `"第一篇文章`"`r`ndate: 2026-12-14`r`ntype: article`r`ntags:`r`n  - ai/llm-wiki`r`ndraft: false`r`naliases:`r`n  - `"第一篇`"`r`n---`r`n`r`n參考 [[llm-wiki#核心概念|LLM Wiki 核心]] 與 [[llm-wiki#^block1|區塊]]。`r`n![[diagram.png|400]]`r`n")
    Write-Utf8File "$dir\wiki\llm-wiki.md" ("---`ntitle: `"LLM Wiki`"`ndate: 2026-12-14`ntype: concept`ntags:`n  - ai/llm-wiki`ndraft: false`naliases:`n  - `"知識庫工作流`"`n---`n`n回到 [[first-post|第一篇文章]] 與 [[index|首頁]]。`n")
} -Assert {
    param($res)
    ($res.ExitCode -eq 0) -and ($res.Output -match "Errors:\s*0") -and ($res.Output -match "Warnings:\s*0")
}

# Test 2: Missing frontmatter or required fields
Run-TestCase -Name "2. Missing required frontmatter fields fails with exit 1" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n[[bad-post|Bad]]"
    Write-Utf8File "$dir\articles\bad-post.md" "---`ntitle: `"缺少欄位`"`ndraft: false`n---`nNo date, tags, or type."
} -Assert {
    param($res)
    ($res.ExitCode -eq 1) -and ($res.Output -match "bad-post\.md") -and ($res.Output -match "date") -and ($res.Output -match "tags") -and ($res.Output -match "type")
}

# Test 3: Broken wikilink
Run-TestCase -Name "3. Broken wikilink fails with exit 1" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n[[does-not-exist|斷鏈]]"
} -Assert {
    param($res)
    ($res.ExitCode -eq 1) -and ($res.Output -match "does-not-exist")
}

# Test 4: Bare alias fails and suggests [[slug|alias]]
Run-TestCase -Name "4. Bare alias fails with exit 1 and suggests piped wikilink" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n[[llm-wiki|LLM Wiki]]"
    Write-Utf8File "$dir\wiki\llm-wiki.md" "---`ntitle: `"LLM Wiki`"`ndate: 2026-12-14`ntype: concept`ntags: [ai/llm-wiki]`ndraft: false`naliases:`n  - `"知識庫工作流`"`n---`n內文"
    Write-Utf8File "$dir\articles\use-bare.md" "---`ntitle: `"裸別名測試`"`ndate: 2026-12-14`ntype: article`ntags: [ai/llm-wiki]`ndraft: false`n---`n請看 [[知識庫工作流]]。"
} -Assert {
    param($res)
    ($res.ExitCode -eq 1) -and ($res.Output -match "llm-wiki\|知識庫工作流")
}

# Test 5: Published page linking to draft:true or raw/ or raw/assets/
Run-TestCase -Name "5. Published page linking to draft or raw fails with exit 1" -Setup {
    param($dir)
    Write-Utf8File "$dir\raw\secret.md" "private note"
    Write-Utf8File "$dir\raw\assets\priv.png" "fake"
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n[[pub-post|公開文]]"
    Write-Utf8File "$dir\articles\wip-draft.md" "---`ntitle: `"草稿`"`ndate: 2026-12-14`ntype: article`ntags: [ai/llm-wiki]`ndraft: true`n---`n草稿內文"
    Write-Utf8File "$dir\articles\pub-post.md" "---`ntitle: `"公開文`"`ndate: 2026-12-14`ntype: article`ntags: [ai/llm-wiki]`ndraft: false`n---`n連到 [[wip-draft|草稿]]、[[raw/secret|私密]]、![[raw/assets/priv.png]]。"
} -Assert {
    param($res)
    ($res.ExitCode -eq 1) -and ($res.Output -match "wip-draft") -and ($res.Output -match "raw/secret") -and ($res.Output -match "raw/assets/priv\.png")
}

# Test 6: Duplicate filename across articles/ and wiki/
Run-TestCase -Name "6. Duplicate filename across folders fails with exit 1" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n[[articles/dup|A]] [[wiki/dup|W]]"
    Write-Utf8File "$dir\articles\dup.md" "---`ntitle: `"重複 A`"`ndate: 2026-12-14`ntype: article`ntags: [ai/llm-wiki]`ndraft: false`n---`nA"
    Write-Utf8File "$dir\wiki\dup.md" "---`ntitle: `"重複 W`"`ndate: 2026-12-14`ntype: concept`ntags: [ai/llm-wiki]`ndraft: false`n---`nW"
} -Assert {
    param($res)
    ($res.ExitCode -eq 1) -and ($res.Output -match "dup\.md|重複檔名|duplicate")
}

# Test 7: Links inside fenced code blocks and inline code are ignored
Run-TestCase -Name "7. Wikilinks inside fenced and inline code blocks are ignored" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n[[code-demo|範例]]"
    Write-Utf8File "$dir\articles\code-demo.md" ("---`ntitle: `"語法範例`"`ndate: 2026-12-14`ntype: article`ntags: [ai/llm-wiki]`ndraft: false`n---`n行內程式碼 ``[[not-a-link]]`` 不該報錯。`n``````markdown`n[[also-not-a-link|示範]]`n```````n")
} -Assert {
    param($res)
    ($res.ExitCode -eq 0) -and ($res.Output -match "Errors:\s*0")
}

# Test 8: Warnings for non-kebab-case filename, orphan, unindexed published page, and uppercase tag
Run-TestCase -Name "8. Non-kebab filename, orphan, unindexed page, and uppercase tag emit Warnings (exit 0)" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n首頁"
    Write-Utf8File "$dir\articles\My_Post.md" "---`ntitle: `"未索引孤兒文`"`ndate: 2026-12-14`ntype: article`ntags:`n  - DevOps_Tag`ndraft: false`n---`n孤兒內容"
} -Assert {
    param($res)
    ($res.ExitCode -eq 0) -and ($res.Output -match "My_Post\.md") -and ($res.Output -match "DevOps_Tag") -and ($res.Output -match "Warnings:\s*[1-9]")
}

# Test 9: Draft page not in index.md produces NO unindexed warning, listed in DRAFTS
Run-TestCase -Name "9. Draft page not in index.md does not trigger unindexed warning" -Setup {
    param($dir)
    Write-Utf8File "$dir\index.md" "---`ntitle: `"首頁`"`ndate: 2026-12-14`ntype: moc`ntags: [ai/llm-wiki]`ndraft: false`n---`n首頁"
    Write-Utf8File "$dir\articles\new-draft.md" "---`ntitle: `"撰寫中草稿`"`ndate: 2026-12-14`ntype: article`ntags: [ai/llm-wiki]`ndraft: true`n---`n草稿內容 [[index|首頁]]"
} -Assert {
    param($res)
    ($res.ExitCode -eq 0) -and ($res.Output -match "Errors:\s*0") -and ($res.Output -match "Warnings:\s*0") -and ($res.Output -match "new-draft\.md")
}

Write-Host "`nTest Summary: $passed passed, $failed failed"
if ($failed -gt 0) { exit 1 }
exit 0
