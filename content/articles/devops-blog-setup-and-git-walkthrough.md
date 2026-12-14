---
title: "從零建置 DevOps 部落格框架與 Git 上傳實戰紀錄"
description: "依實際執行紀錄完整整理主題一（Quartz v4、Obsidian Vault、LLM Wiki、wiki-lint、README）、主題二（Git init/add/commit/remote/push 與 GitHub 檢查），以及 GitHub Pages 排錯上線與 Cua Driver 驗證的每一步指令、輸出與白話解析"
date: 2026-12-14
updated: 2026-12-14
type: article
tags:
  - devops/git
  - devops/github-pages
  - ai/llm-wiki
  - tools/obsidian
  - tools/quartz
draft: false
aliases:
  - "主題一與主題二實作紀錄"
  - "部落格建置與 Git 上傳紀錄"
---

這篇文章完整記錄了我在 Windows 環境從零搭建個人技術部落格的真實歷程（整體設計概念亦可先參考 [[welcome-to-llm-wiki|開始使用 Obsidian + LLM Wiki + Quartz 部落格]]）。全文涵蓋三個階段：

- **主題一（框架建置）**：建立 Quartz v4 靜態網站骨架、對齊 `content/` 的 Obsidian Vault、[[llm-wiki|LLM Wiki 知識庫工作流]] 規範、純 PowerShell 本地體檢腳本與中文操作手冊。
- **主題二（Git 使用指令概念）**：依課堂流程實際操作 `git init`、`.gitignore`、`git add`、`git commit`、`git remote add`、`git push`，並到 GitHub 網頁逐項確認結果。
- **後續進展（上線排錯與桌面驅動驗證）**：啟用 GitHub Pages、排查 Linux 建置權限錯誤使 Actions 亮綠燈，並以專案範圍完成 Cua Driver 唯讀驗證。

> **紀錄原則說明**：本文所有指令、Commit Hash 與截圖皆來自本專案的真實執行結果；無法以 GUI 視窗截圖的非互動終端機步驟，均改貼實際終端輸出原文並註明原因，不使用示意圖冒充截圖。

---

## 主題一：部落格框架建置（Quartz + Obsidian + LLM Wiki）

### 步驟 1-1：盤點本機環境與初始化 Quartz v4 骨架

- **步驟目的**：確認本機可用的開發工具，取得官方 Quartz v4（v4.5.2）引擎骨架，完成繁體中文 `quartz.config.ts`、`quartz.layout.ts` 與 GitHub Pages 自動部署檔 `.github/workflows/deploy.yml`。
- **實際執行的指令**：

```powershell
# 1. 檢查本機開發工具
node -v; npm -v; git --version; gh --version

# 2. 下載官方 Quartz v4 骨架至暫存區（移除上游 .git 與範例後匯入專案）
git clone --depth 1 -b v4 https://github.com/jackyzha0/quartz.git "<scratch>\quartz-v4"

# 3. 驗證 Quartz 4.5.2 內建繁體中文語系檔存在，且 .github/workflows 目錄乾淨
Test-Path "C:\Users\TMP-214\Downloads\DevOps\quartz\i18n\locales\zh-TW.ts"
Get-ChildItem -Force "C:\Users\TMP-214\Downloads\DevOps\.github\workflows" | Format-Table Name
```

- **實際輸出與 GitHub 畫面截圖**：

```text
git version 2.56.0.windows.4
# node、npm、gh 在本機皆回報 CommandNotFoundException，因此決定：
# 1) 網站建置交由 GitHub Actions（ubuntu-latest + Node.js 22）自動完成
# 2) 本地體檢腳本改用 Windows 內建 PowerShell 5.1 撰寫（零額外依賴）

Test-Path "...\quartz\i18n\locales\zh-TW.ts" -> True
```

*(註：上述環境檢查於非互動終端執行，無獨立視窗畫面可擷取，故改貼實際輸出摘要；完整匯入並推送後的專案骨架可見下方 GitHub 實拍截圖。)*

![[github-repo-home.png|GitHub Repo 首頁截圖，顯示 Quartz v4 專案骨架與主要目錄結構]]

- **白話解釋這一步在做什麼**：就像蓋房子前先清點工具箱，再把「把 Markdown 筆記轉成網站」的現成鋼骨（Quartz v4）搬進資料夾，設定好繁體中文與自動過濾草稿（`RemoveDrafts`），同時裝好「自動發佈輸送帶（`.github/workflows/deploy.yml`）」，讓之後每次推上 GitHub 都能自動編譯網頁。

---

### 步驟 1-2：建立 Obsidian Vault 設定、範本與私密草稿區

- **步驟目的**：將 Obsidian Vault 直接對齊 `content/`（與 Quartz 內容根目錄 1:1 一致，避免檔案樹出現工程檔雜訊），寫入共用設定 `.obsidian/app.json`、`core-plugins.json`、`templates.json`，並建立本機私密草稿區 `content/raw/` 與文章/概念頁範本 `content/templates/`。
- **實際執行的指令**：

```powershell
# 檢查電腦是否已安裝 Obsidian
Get-Item "$env:LOCALAPPDATA\Programs\obsidian\Obsidian.exe","$env:LOCALAPPDATA\Obsidian\Obsidian.exe","C:\Program Files\Obsidian\Obsidian.exe" -ErrorAction SilentlyContinue | Select-Object FullName

# 建立完設定檔後，以 PowerShell 驗證三份 JSON 格式與核心欄位值
$app = Get-Content -Raw "content\.obsidian\app.json" | ConvertFrom-Json
$plugins = Get-Content -Raw "content\.obsidian\core-plugins.json" | ConvertFrom-Json
$tpl = Get-Content -Raw "content\.obsidian\templates.json" | ConvertFrom-Json
if ($app.attachmentFolderPath -ne './assets' -or $app.newLinkFormat -ne 'shortest' -or $app.useMarkdownLinks -ne $false -or $app.newFileFolderPath -ne 'raw' -or $tpl.folder -ne 'templates') { Write-Error "Obsidian config mismatch"; exit 1 }
Write-Host "OBSIDIAN_CONFIG_OK: graph=$($plugins.graph), backlink=$($plugins.backlink), templates=$($plugins.templates)"
```

- **實際輸出與 GitHub 畫面截圖**：

```text
FullName
--------
C:\Users\TMP-214\AppData\Local\Programs\obsidian\Obsidian.exe

OBSIDIAN_CONFIG_OK: graph=True, backlink=True, templates=True
```

*(註：本機指令於非互動終端執行，故貼上實際驗證輸出原文；以下為實際推送後在 GitHub 檢視 `content/` 與 `content/raw/` 的真實截圖。)*

![[github-content-folder.png|GitHub content 目錄截圖，顯示與 Obsidian Vault 對齊的資料夾配置]]

![[github-raw-privacy.png|GitHub content/raw 目錄截圖，實證僅上傳 README.md 而私密草稿不外流]]

- **白話解釋這一步在做什麼**：這一步是幫你把「書房（Obsidian）」佈置到一打開就順手——把 Vault 設在 `content/` 讓左側欄只看得到文章；把貼圖設成 `./assets` 讓草稿截圖自然落進 `raw/assets/` 不會外流；把新筆記預設落點設成 `raw/` 不怕手滑發佈；同時準備好 `article.md` 與 `concept.md` 兩張範本，寫新文按一下就能帶入標準檔頭。

---

### 步驟 1-3：建立 LLM Wiki 規範與範例起步內容

- **步驟目的**：建立跨 AI 工具通用的知識庫規範（`WIKI_SCHEMA.md`）、AI 標準作業手冊（`AGENTS.md`）與異動日誌（`wiki-log.md`），並建立 3 份互相串連的範例內容（`content/index.md`、`content/articles/welcome-to-llm-wiki.md`、`content/wiki/llm-wiki.md`）。
- **實際執行的操作與指令**：
  - 此步驟透過編輯工具直接建立上述 6 份 Markdown 文件，並透過 `git diff --cached --name-only` 與 `scripts/wiki-lint.ps1` 驗證其格式與雙向引用（見步驟 1-4 與步驟 2-2）。
- **實際輸出與說明**：
  - *(註：此步驟為檔案撰寫作業，無獨立終端命令輸出；檔案清單與雙向連結驗證結果已於步驟 1-4 的 `wiki-lint.ps1` 實測輸出與上方 `github-content-folder.png` 截圖中證實。)*
  - 核心規則重點：
    1. `content/articles/` 與 `content/wiki/` 一律採英文小寫 kebab-case 檔名。
    2. 一律寫原生 Obsidian 相容的 `[[slug|中文顯示文字]]`，禁止裸別名 `[[別名]]`。
    3. 收錄（`Ingest`，維持 `draft: true`）與發佈（`Publish`，改 `draft: false` 並補 `index.md`）兩階段分離。
- **白話解釋這一步在做什麼**：就像寫一份「AI 助理的員工手冊」外加擺好「第一批樣品屋文章」。有了這套規則，以後不管是哪個 AI 幫你整理筆記，都會用同一套標籤與連結格式，不會越整理越亂。

---

### 步驟 1-4：以 TDD 開發並測試本地審查腳本（`scripts/wiki-lint.ps1`）

- **步驟目的**：打造不依賴 Node.js 或 Python 的 Windows PowerShell 5.1 本地體檢腳本，自動抓出缺 Frontmatter、斷鏈、裸別名、已發佈頁誤連草稿或 `raw/`、重複檔名、命名不合規、孤兒頁與未進首頁索引等問題；採 TDD（先寫測試、確認失敗、再寫程式到全數通過）。
- **實際執行的指令**：

```powershell
# 1. TDD 紅燈：先寫完 9 題測試 scripts/test-wiki-lint.ps1，在主腳本尚未存在時執行
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\test-wiki-lint.ps1

# 2. TDD 綠燈：實作 scripts/wiki-lint.ps1 後重跑 9 題測試，並對實際 content/ 進行體檢
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\test-wiki-lint.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\wiki-lint.ps1
```

- **實際輸出原文**：
  *(註：此步驟為純 PowerShell 終端機自動化測試，於非互動終端執行而無法擷取 GUI 視窗截圖，以下完整貼上實際執行輸出原文。)*

```text
# --- 第一次執行（TDD 紅燈，主腳本尚未建立）---
[FAIL] 1. Valid UTF-8 no-BOM & CRLF vault passes with 0 errors and 0 warnings
  ExitCode: 99
  Output:
MISSING_SCRIPT: C:\Users\TMP-214\Downloads\DevOps\scripts\wiki-lint.ps1 not found
...（共 9 題皆因 MISSING_SCRIPT 失敗）
Test Summary: 0 passed, 9 failed

# --- 實作 scripts/wiki-lint.ps1 後重新執行（TDD 綠燈）---
[PASS] 1. Valid UTF-8 no-BOM & CRLF vault passes with 0 errors and 0 warnings
[PASS] 2. Missing required frontmatter fields fails with exit 1
[PASS] 3. Broken wikilink fails with exit 1
[PASS] 4. Bare alias fails with exit 1 and suggests piped wikilink
[PASS] 5. Published page linking to draft or raw fails with exit 1
[PASS] 6. Duplicate filename across folders fails with exit 1
[PASS] 7. Wikilinks inside fenced and inline code blocks are ignored
[PASS] 8. Non-kebab filename, orphan, unindexed page, and uppercase tag emit Warnings (exit 0)
[PASS] 9. Draft page not in index.md does not trigger unindexed warning

Test Summary: 9 passed, 0 failed

--- REAL VAULT LINT ---
========================================
 LLM Wiki 本地審查報告 (C:\Users\TMP-214\Downloads\DevOps\content)
========================================

[ERRORS] 阻斷型錯誤 (0)
  (無)

[WARNINGS] 建議修正項目 (0)
  (無)

[DRAFTS] 目前草稿清單 (0)
  (無)

[TAGS] 全站標籤統計 (5)
  - #ai/llm-wiki (3)
  - #devops/github-pages (2)
  - #notes/workflow (2)
  - #tools/obsidian (3)
  - #tools/quartz (2)

[SUMMARY] Pages: 3 | Drafts: 0 | Errors: 0 | Warnings: 0
```

- **白話解釋這一步在做什麼**：我們先出了一份 9 題考卷（包含繁體中文無 BOM UTF-8、Windows 換行 CRLF、程式碼區塊內的假連結、裸別名等真實地雷），確認還沒寫程式前考卷真的會不及格（0/9），寫完體檢機後 9 題全過（9/9），最後把這台體檢機拿來掃描我們真正的 `content/`，確認 0 錯誤、0 警告。

---

### 步驟 1-5：撰寫繁體中文 `README.md` 操作手冊

- **步驟目的**：將 Obsidian 開啟教學、日常寫作與 AI 協作四步驟、GitHub Pages 首次設定方式與選配本機 Node.js 22 預覽指令整理成專案首頁手冊。
- **實際執行的操作**：建立 `C:\Users\TMP-214\Downloads\DevOps\README.md` 並納入首次 Git 提交。
- **實際 GitHub 網頁截圖**：

![[github-readme-view.png|GitHub README.md 實際渲染畫面，顯示專案目錄與操作手冊]]

- **白話解釋這一步在做什麼**：就像交屋時附上的「住戶使用手冊」，之後忘記怎麼開 Obsidian、怎麼下指令給 AI 或怎麼開 GitHub Pages 時，打開 Repo 首頁就看得到。

---

## 主題二：Git 使用指令概念與上傳實戰

### 步驟 2-1：`git init` 初始化 `main` 分支與 `.gitignore` 防護測試

- **步驟目的**：在 `C:\Users\TMP-214\Downloads\DevOps` 建立全新的本地 Git 倉庫並指定主分支為 `main`，同時實測 `.gitignore` 是否真的擋住私密草稿、截圖與個人視窗暫存檔。
- **實際執行的指令**：

```powershell
git init -b main
git check-ignore -v content/raw/secret.md content/raw/assets/shot.png content/.obsidian/workspace.json DevOps/歡迎.md
git check-ignore -v content/raw/README.md content/.obsidian/app.json
```

- **實際輸出原文**：
  *(註：此步驟於非互動終端執行，無獨立視窗截圖，以下貼上實際執行輸出原文；實際上傳後未見私密草稿的網頁佐證可對照步驟 1-2 的 `github-raw-privacy.png`。)*

```text
Initialized empty Git repository in C:/Users/TMP-214/Downloads/DevOps/.git/
--- CHECK IGNORE (MUST BE IGNORED) ---
.gitignore:8:content/raw/*	content/raw/secret.md
.gitignore:8:content/raw/*	content/raw/assets/shot.png
.gitignore:12:content/.obsidian/workspace.json	content/.obsidian/workspace.json
.gitignore:17:/DevOps/	"DevOps/\346\255\241\350\277\216.md"
--- CHECK NOT IGNORED ---
.gitignore:9:!content/raw/README.md	content/raw/README.md
```

- **白話解釋這一步在做什麼**：`git init -b main` 等於在資料夾裡裝上「時光機（版本控制）」並把主線取名為 `main`；接著用 `git check-ignore -v` 測試 `.gitignore` 忽略名單，親眼確認私密草稿、草稿截圖、Obsidian 個人視窗狀態和本機實驗資料夾都會被擋在門外，只有 `content/raw/README.md` 和共用設定檔會被放行。

---

### 步驟 2-2：`git add` 選擇性暫存專案檔案

- **步驟目的**：只把該進版本庫的專案檔案放進暫存區（Staging Area），明確排除暫存檔與個人設定，並在提交前稽核清單。
- **實際執行的指令**：

```powershell
git add .github/workflows/deploy.yml .gitignore .gitattributes .node-version .npmrc .prettierignore .prettierrc AGENTS.md WIKI_SCHEMA.md wiki-log.md README.md quartz/ quartz.config.ts quartz.layout.ts package.json package-lock.json tsconfig.json globals.d.ts index.d.ts Dockerfile LICENSE.txt CODE_OF_CONDUCT.md content/index.md content/articles/ content/wiki/ content/assets/.gitkeep content/raw/README.md content/templates/ content/.obsidian/app.json content/.obsidian/core-plugins.json content/.obsidian/templates.json scripts/wiki-lint.ps1 scripts/test-wiki-lint.ps1 docs/superpowers/

# 稽核暫存區內（扣除 quartz/ 核心引擎外）的所有檔案清單
git diff --cached --name-only | Where-Object { $_ -notmatch '^quartz/' } | Sort-Object
```

- **實際輸出原文**：
  *(註：此步驟於非互動終端執行，故貼上實際稽核輸出原文。)*

```text
TOTAL_STAGED=208

.gitattributes
.github/workflows/deploy.yml
.gitignore
.node-version
.npmrc
.prettierignore
.prettierrc
AGENTS.md
CODE_OF_CONDUCT.md
content/.obsidian/app.json
content/.obsidian/core-plugins.json
content/.obsidian/templates.json
content/articles/welcome-to-llm-wiki.md
content/assets/.gitkeep
content/index.md
content/raw/README.md
content/templates/article.md
content/templates/concept.md
content/wiki/llm-wiki.md
Dockerfile
docs/superpowers/plans/2026-12-14-llm-wiki-quartz-blog.md
docs/superpowers/plans/2026-12-14-llm-wiki-quartz-blog.pdf
docs/superpowers/specs/2026-12-14-llm-wiki-quartz-blog-design.md
docs/superpowers/specs/2026-12-14-llm-wiki-quartz-blog-design.pdf
globals.d.ts
index.d.ts
LICENSE.txt
package.json
package-lock.json
quartz.config.ts
quartz.layout.ts
README.md
scripts/test-wiki-lint.ps1
scripts/wiki-lint.ps1
tsconfig.json
WIKI_SCHEMA.md
wiki-log.md
```

- **白話解釋這一步在做什麼**：`git add` 就像「出貨前把要寄的商品裝進紙箱（暫存區）」。比起無腦下 `git add .`，指定路徑再搭配 `git diff --cached --name-only` 檢查一次，就能 100% 確定沒有把草稿或個人設定不小心裝進箱子。

---

### 步驟 2-3：`git commit` 建立本機版本存檔（初始提交 + `baseUrl` 更新）

- **步驟目的**：將暫存區內容正式拍成第一個版本快照（`05ff81c`）；待 GitHub Repo 名稱確定為 `MyNetSucc/devops-blog` 後，更新 `quartz.config.ts` 的 `baseUrl` 並建立第二筆提交（`82e800e`）。
- **實際執行的指令**：

```powershell
# 第一次提交：建立部落格初始框架（因本機無全域 ~/.gitconfig，先設定 repo 本機作者資訊）
git config --local user.name "Blog Author"
git config --local user.email "blog-author@users.noreply.github.com"
git commit -m "feat: 初始化 DevOps 學習歷程部落格框架"
git rev-parse HEAD

# 第二次提交：將 quartz.config.ts 的 baseUrl 改為 MyNetSucc.github.io/devops-blog 後提交
git add quartz.config.ts
git commit -m "chore: 設定 GitHub Pages baseUrl"
git rev-parse HEAD
```

- **實際輸出原文**：
  *(註：此步驟於非互動終端執行，故貼上實際輸出原文；推送後的線上紀錄對照見步驟 2-6 的 `github-commits-main.png`。)*

```text
[main (root-commit) 05ff81c] feat: 初始化 DevOps 學習歷程部落格框架
 208 files changed, 34612 insertions(+)
05ff81c6b4bc3de0f9e1b03dd80f64d857e3942f

[main 82e800e] chore: 設定 GitHub Pages baseUrl
 1 file changed, 2 insertions(+), 2 deletions(-)
82e800e8ac8caa806f6068b4108d2e574a69bfe4
```

- **白話解釋這一步在做什麼**：`git commit` 就是「把封好的紙箱貼上標籤與日期，正式蓋章存檔」。每一筆提交都會拿到一組獨一無二的編號（Commit Hash，例如 `05ff81c`、`82e800e`），未來改壞任何檔案都能隨時回到這一刻。

---

### 步驟 2-4：`git remote add` 綁定遠端 GitHub 倉庫

- **步驟目的**：把本機 `Downloads\DevOps` 倉庫與 GitHub 上新建的公開倉庫 `https://github.com/MyNetSucc/devops-blog.git` 連結起來，並取名為預設遠端代號 `origin`。
- **實際執行的指令**：

```powershell
git remote add origin https://github.com/MyNetSucc/devops-blog.git
git remote -v
```

- **實際輸出原文**：
  *(註：此步驟於非互動終端執行，故貼上實際執行輸出原文。)*

```text
origin	https://github.com/MyNetSucc/devops-blog.git (fetch)
origin	https://github.com/MyNetSucc/devops-blog.git (push)
```

- **白話解釋這一步在做什麼**：就像在手機通訊錄裡把「GitHub 雲端倉庫的長網址」存成聯絡人 `origin`，以後只要喊 `origin`，Git 就知道要把檔案寄到哪裡。

---

### 步驟 2-5：`git push -u origin main` 推送到 GitHub

- **步驟目的**：將本機 `main` 分支的兩筆提交（`05ff81c`、`82e800e`）推送到遠端 `origin`，並用 `-u` 記住上下游追蹤關係。
- **實際執行的過程與指令**：
  1. 首次準備推送前先檢查本機憑證（`git credential fill` 關閉互動提示），因本機尚未登入 GitHub 且未安裝 `gh` 與 SSH 金鑰，因此停下回報、不改用其他帳號。
  2. 待作者建立 `MyNetSucc/devops-blog` 並於本機登入 GitHub 後，執行正式推送與狀態驗證：

```powershell
git push -u origin main
git status -sb; git log -2 --oneline
```

- **實際輸出原文**：
  *(註：此步驟於非互動終端執行，故貼上實際執行輸出原文；推送成功後的雲端結果見步驟 2-6 截圖。)*

```text
To https://github.com/MyNetSucc/devops-blog.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.

## main...origin/main
82e800e chore: 設定 GitHub Pages baseUrl
05ff81c feat: 初始化 DevOps 學習歷程部落格框架
```

- **白話解釋這一步在做什麼**：`git push` 就是「把本機存檔的紙箱寄上 GitHub 雲端」。加上 `-u`（`--set-upstream`）後，Git 會把本機 `main` 和雲端 `origin/main` 綁成一對，以後更新文章只需要打簡短的 `git push` 就好。

---

### 步驟 2-6：GitHub 網頁端實際檢查（Commits 與 Actions）

- **步驟目的**：實際打開 GitHub 網頁確認 2 筆 Commit 都已完整上雲端、檔案目錄結構無誤，並檢查自動部署 Workflow 的觸發狀態。
- **實際檢查的頁面**：
  - 提交紀錄：`https://github.com/MyNetSucc/devops-blog/commits/main`
  - 自動部署：`https://github.com/MyNetSucc/devops-blog/actions`
- **實際 GitHub 網頁截圖**：

![[github-commits-main.png|GitHub main 分支 Commits 提交紀錄截圖，列出初始框架與 baseUrl 更新]]

![[github-actions.png|GitHub Actions 首次觸發紀錄截圖，顯示 Pages 尚未啟用前的執行狀態]]

- **白話解釋這一步在做什麼**：從截圖可以清楚看到：
  1. `05ff81c` 與 `82e800e` 兩筆提交都已順利出現在 GitHub 的 `main` 分支上。
  2. GitHub Actions 的 `Deploy Quartz site to GitHub Pages #1` 在推送後馬上自動啟動執行；畫面上的紅色叉號（`1 / 2`）代表編譯與部署兩個工作裡有一個失敗，原因是 **Repo 的 Settings → Pages → Source 尚未切換為 `GitHub Actions`**（所以首次造訪 `https://MyNetSucc.github.io/devops-blog/` 仍是 404）。只要在 GitHub 設定開啟 GitHub Actions 作為 Pages 來源並重跑 workflow，部落格就會正式上線！

---

## 後續進展：GitHub Pages 正式上線與 Cua Driver 驗證

### 步驟 3-1：啟用 GitHub Pages、排查 Linux 建置權限並驗證部落格上線

- **步驟目的**：以已登入的 `MyNetSucc` 帳號透過 GitHub REST API 將 Pages 的 `build_type` 設為 `workflow`（GitHub Actions），排查首次建置失敗原因並確認公開部落格與文章頁均回傳 HTTP 200。
- **實際執行的操作與指令**：
  1. 呼叫 `PUT /repos/MyNetSucc/devops-blog/pages` 傳入 `{"build_type":"workflow"}`，並觸發 `deploy.yml`（Run #3）。
  2. 讀取 Run #3（Job `151523860164`）日誌發現失敗原因為 Windows 提交的 `quartz/bootstrap-cli.mjs` 在 Linux runner 缺少 `+x` 執行權限，導致 `npx quartz build` 報錯 `sh: 1: quartz: Permission denied`（exit code 127）。
  3. 修改 `.github/workflows/deploy.yml` 改為 `node --no-deprecation ./quartz/bootstrap-cli.mjs build` 後提交推送（Commit `58b4c58`），觸發 Run #4 並在部署完成後驗證線上網址：

```powershell
git add .github/workflows/deploy.yml
git commit -m "fix: 以 node 直接執行 Quartz build 避免 Linux 權限錯誤"
git push origin main
```

- **實際輸出與線上截圖**：

```text
PAGES_UPDATED=True
PAGES_GET build_type=workflow html_url=https://mynetsucc.github.io/devops-blog/

LATEST_RUN #4 id=49252409906 sha=58b4c58 status=completed conclusion=success
  JOB name=build status=completed conclusion=success
  JOB name=deploy status=completed conclusion=success

URL=https://MyNetSucc.github.io/devops-blog/ | HTTP=200 | LEN=32602 | TITLE=DevOps 學習歷程與知識庫 | DevOps LLM Wiki
URL=https://MyNetSucc.github.io/devops-blog/articles/devops-blog-setup-and-git-walkthrough | HTTP=200 | LEN=92446
URL=https://MyNetSucc.github.io/devops-blog/assets/github-repo-home.png | HTTP=200 | LEN=144551
```

![[github-actions-green.png|GitHub Actions 部署成功截圖，顯示修正權限後轉為綠燈通過]]

![[github-pages-live-home.png|GitHub Pages 公開部落格首頁截圖，顯示繁體中文導覽與右側關係圖譜]]

- **白話解釋這一步在做什麼**：把 GitHub Pages 的發佈開關切到 `GitHub Actions` 後，我們實戰解了一個很經典的跨平台（Windows → Linux）DevOps 小地雷：Windows 沒有檔案執行權限位元，所以改用 `node` 直接啟動建置腳本，立刻讓 Run #4 亮綠燈、30 秒內把整個繁中部落格（含關聯圖譜與反向連結）送上公開網址。

---

### 步驟 3-2：安裝 Cua Driver 本體、專案範圍 MCP 註冊與無害桌面驗證

- **步驟目的**：僅安裝開源專案 `trycua/cua` 的 Cua Driver 本體（不裝 Cua Spaces App、不登入帳號、不設為全域或連接其他 Agent），以本專案專屬 MCP 接上 Antigravity，並以唯讀指令完成無害驗證。
- **實際執行的操作與指令**：
  1. 讀取官方安裝腳本 `https://cua.ai/driver/install.ps1` 與 `trycua/cua` GitHub Releases，確認穩定版本為 **`cua-driver 0.73.7`**（`cua-driver-rs-v0.73.7`）。
  2. 為避免預設安裝腳本自動連接 Claude Code / Codex / Cursor 或建立開機排程，下載官方腳本後以隔離參數執行：

```powershell
$env:CUA_DRIVER_NO_CONNECT = "1"
$env:CUA_DRIVER_NO_TEST = "1"
powershell -NoProfile -ExecutionPolicy Bypass -File "<scratch>\cua-driver-install.ps1" -NoConnect -NoAutoStart -NoTest

# 系統體檢與無害唯讀驗證（透過 cua-driver.exe mcp --direct 執行 initialize、get_screen_size、list_windows）
cua-driver.exe doctor
```

  3. 於本專案 `.agents/plugins/cua-driver/` 建立 `plugin.json` 與 `mcp_config.json`（使用 `args: ["mcp", "--direct"]`，僅限本專案隨開隨用，且**不納入公開 Git Repo**）。
- **實際輸出原文**：
  *(註：此步驟於非互動終端驗證，且為避免在公開文章揭露個人桌面視窗細節，故貼上精簡後的實際驗證結果原文。)*

```text
==> verified cua-driver-rs-0.73.7-windows-x86_64.zip against SHA256SUMS
==> verified the Authenticode signatures of the staged executables
cua-driver 0.73.7

[ok  ] binary: cua-driver 0.73.7 (x86_64-windows)
[ok  ] interactive session: session 5 has an attached interactive desktop
[ok  ] UI Automation: CoCreateInstance(CUIAutomation) succeeded
[ok  ] EnumWindows visible: 15 windows

# MCP stdio 握手與唯讀工具實測（EXIT=0）：
serverInfo: { name: "cua-driver", version: "0.73.7" }
get_screen_size -> Main display: 1920x1200 pixels @ 1.5x
list_windows    -> Found 15 window(s) across 11 app(s); 14 on-screen

# 隔離確認：
AUTOSTART_TASK_EXISTS=False | SPACES_APP_EXISTS=False | GLOBAL_SKILL_EXISTS=False
```

- **白話解釋這一步在做什麼**：替本專案裝上可控的桌面自動化驅動（Cua Driver 0.73.7），同時嚴守安全邊界——只裝核心驅動、不註冊全域、不開背景常駐、不進公開 Repo，並用「讀螢幕解析度與視窗清單」這類完全不會動到任何檔案或帳號的唯讀呼叫確認連線正常。

---

## 相關閱讀

- [[welcome-to-llm-wiki|開始使用 Obsidian + LLM Wiki + Quartz 部落格]]
- [[llm-wiki|LLM Wiki 知識庫工作流]]
- [[index|首頁總目錄]]
