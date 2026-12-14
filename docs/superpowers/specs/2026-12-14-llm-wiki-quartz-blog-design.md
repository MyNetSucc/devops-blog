# Obsidian + LLM Wiki + Quartz v4 個人部落格設計文件

- **日期**：2026-12-14
- **專案目錄**：`C:\Users\TMP-214\Downloads\DevOps`
- **架構方案**：方案 A（單一 Repo 整合架構）

---

## 1. 目標與核心理念（Intent & Why）

建立一個「**作者專注寫作、AI 負責知識圖譜維護、本地用 Obsidian 審查、透過 Quartz v4 自動發佈到 GitHub Pages**」的個人部落格系統。

核心分工如下：
- **作者（人類）**：專注在產出文章內容與想法，並在發佈前於本地 Obsidian 審查文章品質、標籤與關聯圖譜。
- **LLM Wiki 工作流（AI 代理人）**：遵循明確的 Schema 規範，負責整理 Frontmatter、維護一致的標籤體系、抽取可重用概念頁、建立雙向 `[[wikilinks]]` 引用、更新總索引與異動日誌，以及執行知識庫健康檢查（Lint）。
- **Obsidian（本地編輯與審查工具）**：提供即時的 Markdown 編輯、反向連結（Backlinks）、關聯圖譜（Graph View）與範本功能。
- **Quartz v4 + GitHub Pages（呈現與發佈層）**：原生相容 Obsidian 語法，將 `content/` 編譯成靜態 HTML 網站並透過 GitHub Actions 自動部署上線。

---

## 2. 目標、非目標與反目標（Goals, Non-Goals, Anti-Goals）

### 目標（Goals）
1. **低摩擦寫作與收錄**：作者可隨時在 `content/raw/` 丟入原始筆記/素材，或直接在 `content/articles/` 以 `draft: true` 撰寫文章，不需操心網站建置細節。
2. **標準化 LLM Wiki 維護介面**：透過 `AGENTS.md`、`WIKI_SCHEMA.md`、`content/index.md`、`wiki-log.md` 明確定義 AI 操作規則（收錄 Ingest、發佈 Publish、查詢 Query、審查 Lint），讓不同 AI 工具（Antigravity、Claude Code、Gemini CLI 等）皆能一致維護。
3. **發佈前安全審查機制**：
   - `content/raw/` 同時受 `.gitignore` 與 Quartz `ignorePatterns` 雙重隔離，永不進入公開 Git Repo 或網站。
   - `content/` 內未審查完成的文章使用 `draft: true`，Quartz 的 `RemoveDrafts` 外掛會自動過濾不發佈，等作者於 Obsidian 審查並改為 `draft: false` 後才隨 `git push` 上線。
4. **Windows 零依賴本地審查腳本**：提供 `scripts/wiki-lint.ps1`（純 PowerShell 5.1），在不依賴 Node.js / Python 的情況下，能一鍵檢查斷鏈、裸別名、缺少 Frontmatter、命名規範、草稿清單、孤兒文章、以及公開文章是否誤引用到 `draft: true` 或 `raw/`。
5. **自動化 GitHub Pages 部署**：提供 `.github/workflows/deploy.yml`，推送至 `main` 分支即自動建置 Quartz v4 並發佈至 GitHub Pages。
6. **乾淨的 Obsidian 檢視體驗**：Obsidian Vault 直接對齊 `content/`，並預先配置 `content/.obsidian/`，讓 Obsidian 檔案樹天生排除 Quartz 程式碼與工程資料夾，專注呈現文章、草稿與範本。

### 非目標（Non-Goals）
- 不建立動態後端、CMS 資料庫、登入系統或留言伺服器（若未來需要留言如 Giscus 可作為後續擴充）。
- 不實作雙 Repo 私密/公開同步管線（已由選擇方案 A 排除）。
- 不在目前階段強制安裝本機 Node.js（本地即時預覽 Quartz 網頁列為選配，提供文件指引）。
- 不客製化重寫 Quartz 前端元件，優先採用 Quartz v4 官方內建元件與佈局設定。

### 反目標（Anti-Goals — 即使技術上能動也算失敗的情況）
- **私密草稿外洩**：`content/raw/` 內的未公開筆記或截圖被意外 `git add` 進公開 Repo 或發佈至網站。
- **Obsidian 介面雜亂**：打開 Vault 後在檔案樹或 Graph View 看到 `quartz/`、`node_modules/`、`docs/`、`.github/` 等工程檔案。
- **連結在 Obsidian 與 Quartz 行為不一致**：例如使用不相容的相對路徑或非標準語法，導致 Obsidian 看得到但 Quartz 網頁斷鏈。
- **標籤失控（Tag Explosion）**：AI 每次收錄文章都自創同義或不同大小寫的重複標籤，導致標籤系統失去聚合管理意義。
- **破壞 Quartz 上游升級路徑**：過度魔改 `quartz/` 核心原始碼，導致日後無法平滑更新 Quartz。

---

## 3. 環境與技術限制（Constraints）

- **作業系統**：Windows，專案路徑為 `C:\Users\TMP-214\Downloads\DevOps`（目前為空資料夾）。
- **本機已安裝工具**：`git`（2.56.0）、Windows PowerShell 5.1。
- **本機目前未安裝工具**：`node`、`npm`、`python`、`gh` 目前皆不在 PATH 中。
  - **影響 1（Quartz 建置）**：本機目前無法執行 `npx quartz build --serve` 做網頁預覽，但 **GitHub Actions**（`ubuntu-latest` + Node.js 22）可完整負責雲端建置與部署。
  - **影響 2（Quartz 初始化）**：實作階段將以 `git clone --depth 1 -b v4 https://github.com/jackyzha0/quartz.git` 取得乾淨的 Quartz v4 骨架（移除上游 `.git` 後重新初始化專案自己的 Git Repo，分支為 `main`）。
  - **影響 3（本地 Lint 腳本）**：必須以純 Windows PowerShell 5.1 編寫並正確處理 UTF-8（繁體中文檔名與內文），不可依賴 Node.js 或 Python。
- **GitHub Pages 託管限制**：免費版 GitHub 帳號須使用 Public Repository 才能啟用 GitHub Pages；因此敏感未公開草稿必須嚴格保留在 `.gitignore` 的 `content/raw/` 內。

---

## 4. 架構方案比較（Approaches）

| 面向 | 方案 A：單一 Repo 整合架構（已選用） | 方案 B：雙 Repo 分離（私密 Wiki + 公開 Quartz） |
|------|--------------------------------------|-------------------------------------------------|
| **結構** | `DevOps/` 為 Quartz 專案根目錄、`DevOps/content/` 為 Obsidian Vault；`content/raw/` 留本機（`.gitignore` + Quartz 排除），其餘 `content/` 進 Git 並發佈 | `vault/`（私人 Repo）與 `site/`（公開 Quartz Repo）分離，透過同步腳本複製 `publish: true` 檔案 |
| **優點** | 單一 Git 歷史、零同步摩擦、Obsidian Graph View 直接對應公開網站結構 | 連草稿都能備份到私人 GitHub，私密與公開物理隔離 |
| **取捨** | commit 進 `content/` 的 `draft: true` 文章雖不出現於網頁，但在公開 Repo 原始碼仍可見（需用本機 `content/raw/` 隔離私密素材） | 多一道同步步驟、管理兩個 Repo、公開文章若引用私密筆記會導致網站斷鏈 |

**選用理由**：作者的核心目標是「專注寫文章、本地審查、上線 GitHub Pages」，方案 A 維護負擔最低，搭配本機 `content/raw/` 與 `content/` 的 `draft: true` 雙層保護即可兼顧隱私與順暢流程。

---

## 5. 系統設計（Architecture & Concrete Design）

### 5.1 目錄結構

> **設計修正（Vault 根目錄對齊 Quartz）**：為避免 Obsidian 左側檔案樹被 Quartz 工程檔（`quartz/`、`node_modules/`、`docs/` 等）干擾，且避免 Obsidian 根目錄與 Quartz `content/` 根目錄不同步造成 `[[content/...]]` 斷鏈，**Obsidian Vault 直接開啟 `DevOps\content\`**；`raw/` 與 `templates/` 放在 `content/` 內，並同時列入 `.gitignore`（`content/raw/*`）與 Quartz `ignorePatterns`（雙重隔離，絕不發佈）。

```text
C:\Users\TMP-214\Downloads\DevOps\
├── .github/
│   └── workflows/
│       └── deploy.yml             # Push 到 main 時自動建置 Quartz v4 並部署至 GitHub Pages
├── content/                       # [Obsidian Vault 根目錄 = Quartz 內容根目錄]
│   ├── .obsidian/                 # Obsidian Vault 設定（Quartz ignorePatterns 排除）
│   │   ├── app.json               # 相對路徑 ./assets、shortest wikilinks、新檔預設進 raw/
│   │   ├── core-plugins.json      # backlink、graph、tag-pane、templates、outgoing-link 等
│   │   └── templates.json         # 指向 templates/
│   ├── raw/                       # [本機專用] 原始筆記與草稿（gitignored + Quartz ignorePatterns）
│   │   ├── README.md              # 說明用途（唯一受 Git 追蹤的檔案，其餘 content/raw/* 全忽略）
│   │   └── assets/                # 本機草稿貼圖（自動受 content/raw/* 保護不外流）
│   ├── templates/                 # [不發佈] Obsidian 範本（Quartz ignorePatterns 排除）
│   │   ├── article.md             # 部落格文章範本（預設 draft: true）
│   │   └── concept.md             # Wiki 概念頁範本
│   ├── index.md                   # 部落格首頁 + LLM Wiki 總目錄（MOC）
│   ├── articles/                  # 部落格正式文章（長文、心得、教學）
│   ├── wiki/                      # 常青概念與主題知識頁（供文章互相 [[引用]]）
│   └── assets/                    # 正式文章嵌入的圖片與附件
├── scripts/
│   └── wiki-lint.ps1              # Windows PowerShell 本地審查與健康檢查腳本
├── docs/
│   └── superpowers/specs/         # 設計文件（位於 Vault 與 Quartz 外）
├── AGENTS.md                      # AI 代理人指令手冊（定義 LLM Wiki 操作流程與邊界）
├── WIKI_SCHEMA.md                 # LLM Wiki 規範（Frontmatter、標籤體系、命名與引用規則）
├── wiki-log.md                    # 遞增式維護紀錄（記錄每次收錄、發佈、審查）
├── quartz.config.ts               # Quartz v4 網站與外掛設定
├── quartz.layout.ts               # Quartz v4 版面設定（導覽列、Graph、Backlinks、TOC、Search）
├── quartz/                        # Quartz v4 核心引擎（保持上游乾淨結構）
├── package.json
├── package-lock.json
├── .gitignore
└── README.md                      # 使用手冊（Obsidian 開啟方式、寫作發佈流程、GitHub Pages 設定）
```

### 5.2 LLM Wiki 規範（`WIKI_SCHEMA.md` + `AGENTS.md`）

#### Frontmatter 統一格式
每篇位於 `content/articles/` 或 `content/wiki/` 的文章皆包含標準 YAML Frontmatter：

```yaml
---
title: "文章標題"
description: "一到兩句摘要，顯示於預覽卡片與 SEO"
date: 2026-12-14
updated: 2026-12-14
type: article          # article（部落格文章）| concept（Wiki 概念頁）| moc（索引頁）
tags:
  - devops/ci-cd
  - obsidian
draft: true            # 審查完成改為 false 才會出現在公開網站
aliases: []            # 可選：供 [[雙向引用]] 使用的別名
---
```

#### 檔案命名與網址慣例（Canonical Filename / URL Slug）
- `content/articles/` 與 `content/wiki/` 內的 Markdown 檔案一律採用**英文小寫 kebab-case**（正則 `^[a-z0-9]+(-[a-z0-9]+)*\.md$`，例如 `llm-wiki-workflow.md`、`obsidian-quartz-publishing.md`），確保 GitHub Pages 公開網址乾淨簡短且跨平台穩定。
- 文章與概念頁的繁體中文顯示名稱寫在 YAML Frontmatter 的 `title` 與 `aliases` 中；於 Obsidian 撰寫連結時，透過別名自動補全插入 `[[llm-wiki-workflow|LLM Wiki 工作流]]`，兼顧閱讀直覺與網址美觀。
- `content/raw/` 內的本機原始草稿不限制檔名（可用中文隨手記錄），由 AI 於 `Ingest` 階段自動轉換為英文 kebab-case 檔名。
- `scripts/wiki-lint.ps1` 會檢查 `content/articles/` 與 `content/wiki/` 檔名是否符合英文小寫 kebab-case（不符時發出 Warning）。

#### 標籤與互相引用原則
- **受控標籤體系（Tag Taxonomy）**：
  - 全小寫英數與連字號（kebab-case），支援 `/` 兩層分類（如 `devops/github-pages`、`ai/llm-wiki`、`tools/obsidian`）。
  - `WIKI_SCHEMA.md` 維護「已核准主分類清單」；AI 收錄文章時優先沿用既有標籤，僅在必要時新增並同步登記於 `WIKI_SCHEMA.md`。
  - 每篇文章建議 2–5 個標籤，避免過多無效標籤。
- **雙向連結與概念抽取（Cross-Referencing）**：
  - 一律使用原生 Obsidian 與 Quartz 皆相容的最短路徑 Wikilink：`[[檔名]]` 或 `[[檔名|顯示文字]]`（Quartz 的 `CrawlLinks` 設為 `markdownLinkResolution: "shortest"`）。
  - **嚴格遵守原生 Obsidian 別名規則**：`aliases` 僅供 Obsidian 自動補全產生 `[[檔名|別名]]` 使用；**不可寫裸別名 `[[別名]]`**（原生 Obsidian 無法解析裸別名，點擊會誤建空白檔案），`wiki-lint.ps1` 會將裸別名標記為錯誤並提示正確寫法。
  - 當同一關鍵概念在 2 篇以上文章出現，或作者要求整理成知識點時，AI 在 `content/wiki/` 建立獨立概念頁（`type: concept`），並在相關文章中建立引用。
  - **禁止跨界連結**：已發佈文章（`draft: false`）不可引用 `raw/` 檔案，也不可引用尚未發佈的 `draft: true` 文章（避免網站上出現死鏈）；`wiki-lint.ps1` 會主動偵測並報錯。

#### 四大 LLM Wiki 標準操作（寫入 `AGENTS.md`）
為確保 `main` 分支隨時可安全推上 GitHub Pages 而不會因草稿產生斷鏈，將「收錄整理」與「正式發佈」分為兩階段：
1. **收錄與整理（Ingest / Compile）**：讀取作者寫好的 `content/raw/` 草稿或 `content/articles/` 初稿 → 補齊 Frontmatter 與既有標籤 → 將該草稿引用的 `raw/assets/` 圖片搬移至 `content/assets/`（或對應 `assets/`）並更新圖片引用 → 在**新草稿內部**補上指向既有文章/概念頁的出站 `[[wikilinks]]` → 必要時建立 `draft: true` 的新概念頁 → **保持 `draft: true`，暫不修改 `content/index.md` 或既有已發佈文章** → 追加紀錄到 `wiki-log.md`，交由作者在 Obsidian 審查。
2. **正式發佈（Publish）**：作者在 Obsidian 審查完畢後，將文章（及相關新概念頁）改為 `draft: false`（可由作者手動或請 AI 執行 Publish）→ AI 補齊 `content/index.md` 總目錄條目、視需要於既有相關文章補上「相關閱讀」入站連結 → 執行 `.\scripts\wiki-lint.ps1` 確認零錯誤 → 追加發佈紀錄到 `wiki-log.md` → 作者 `git commit` + `git push` 自動上線。（備註：即使作者只手動改 `draft: false` 就直接 push，Quartz 內建的 Explorer 與 Backlinks 仍會自動顯示新文章與反向連結，不會造成壞頁。）
3. **查詢與綜合（Query）**：根據 `content/index.md` 與 `content/` 既有知識回答問題、找出可串聯的舊文章，必要時將整理成果存成新筆記。
4. **審查與健檢（Lint）**：先執行 `.\scripts\wiki-lint.ps1`，再結合語意檢查：斷鏈、裸別名、重複檔名、孤兒頁、缺少描述或日期、重複/非規範標籤、已發佈頁誤連草稿頁或 `raw/`、以及 `content/index.md` 遺漏條目，提出具體修正建議。

### 5.3 Obsidian 本地工作區設定（`content/.obsidian/`）

- `content/.obsidian/app.json`：
  - `useMarkdownLinks: false`（強制使用 `[[wikilinks]]`）
  - `newLinkFormat: "shortest"`（與 Quartz `shortest` 解析完全對齊）
  - `attachmentFolderPath: "./assets"`（**按所在目錄隔離附件**：在 `raw/` 貼圖會落入受 `.gitignore` 保護的 `raw/assets/` 不外流；在 `articles/` 或 `wiki/` 貼圖則落入對應公開目錄下的 `assets/`）
  - `newFileLocation: "folder"`、`newFileFolderPath: "raw"`（快捷新增筆記預設落入本機草稿區，避免誤發佈）
  - `userIgnoreFilters`：排除 `templates/`，讓搜尋與關聯圖譜不受範本干擾（因 Vault 根目錄即為 `content/`，左側檔案樹天生就不會出現任何 Quartz 工程檔案，不需 CSS hack）。
- `content/.obsidian/core-plugins.json`：啟用 `file-explorer`、`global-search`、`switcher`、`graph`、`backlink`、`outgoing-link`、`tag-pane`、`page-preview`、`templates`、`outline`、`word-count`。
- `content/.obsidian/templates.json`：設定 `folder: "templates"`。
- `.gitignore` 規則：
  - 忽略 `content/raw/*` 但保留 `!content/raw/README.md`（連帶保護 `content/raw/assets/`）
  - 忽略 `content/.obsidian/workspace.json`、`content/.obsidian/workspace-mobile.json`、`content/.obsidian/cache`（保留團隊/本機一致的 `app.json`、`core-plugins.json`、`templates.json`）
  - 忽略 `node_modules/`、`public/`、`.quartz-cache/`

### 5.4 Quartz v4 與 GitHub Pages 設定

- **`quartz.config.ts`**：
  - `pageTitle`: `"My LLM Wiki"`（可隨時修改，集中在檔案頂部附繁體中文註解）
  - `locale`: `"zh-TW"`
  - `baseUrl`: `"<your-github-username>.github.io/<your-repo-name>"`（附註解與 `README.md` 說明，推上 GitHub 前填入實際值）
  - `ignorePatterns`: `["private", "raw", "templates", ".obsidian"]`
  - `filters`: 保留 `Plugin.RemoveDrafts()`（確保 `draft: true` 不會出現在網站）
  - `transformers`: `FrontMatter`、`CreatedModifiedDate`、`SyntaxHighlighting`、`ObsidianFlavoredMarkdown`、`GitHubFlavoredMarkdown`、`TableOfContents`、`CrawlLinks({ markdownLinkResolution: "shortest" })`、`Description`、`Latex`
  - `emitters`: `AliasRedirects`、`ComponentResources`、`ContentPage`、`FolderPage`、`TagPage`、`ContentIndex`、`Assets`、`Static`、`NotFoundPage`
- **`quartz.layout.ts`**：
  - 左側欄：網站標題、搜尋列、暗黑模式切換、檔案瀏覽器（Explorer）
  - 右側欄：局部/全域關聯圖譜（Graph）、文章目錄（TableOfContents）、反向連結（Backlinks）
  - 內文區：麵包屑（Breadcrumbs）、文章標題、中繼資訊（日期/閱讀時間）、標籤列（TagList）
- **`.github/workflows/deploy.yml`**：
  - 觸發條件：`push` 至 `main` 分支，以及手動 `workflow_dispatch`。
  - 權限：`contents: read`、`pages: write`、`id-token: write`。
  - 步驟：Checkout（`fetch-depth: 0` 以保留 git 建立/更新日期）→ `actions/setup-node@v4`（Node 22 + npm cache）→ `npm ci` → `npx quartz build` → `actions/upload-pages-artifact@v3`（`path: public`）→ `actions/deploy-pages@v4`。

### 5.5 本地審查腳本（`scripts/wiki-lint.ps1`）

使用純 Windows PowerShell 5.1 編寫，支援 UTF-8 繁體中文，掃描 `content/`（排除 `content/raw/`、`content/templates/`、`content/.obsidian/`）並輸出清楚的分類報告（Exit code `0` 代表無錯誤，`1` 代表有阻斷型錯誤）：
1. **Frontmatter 檢查（Error/Warning）**：檢查 `content/articles/` 與 `content/wiki/` 是否缺少 YAML frontmatter 或必填欄位（`title`、`date`、`tags`、`type`）。
2. **Wikilink 斷鏈與裸別名檢查（Error）**：解析所有 `[[target]]` / `[[target|alias]]` / `[[target#heading]]`（排除程式碼區塊），驗證目標頁存在於 `content/`（僅比對檔名或相對路徑，符合原生 Obsidian 規則）或為 `content/**/assets/` 附件檔；若發現裸別名 `[[alias]]`，回報 Error 並提示正確的 `[[filename|alias]]` 寫法；同時偵測不同目錄下的重複檔名（會造成 shortest wikilink 歧義）。
3. **跨界/草稿引用檢查（Error）**：偵測已發佈文章（`draft: false`）是否引用到 `raw/`、`raw/assets/` 或另一篇 `draft: true` 的文章（會導致線上網站斷鏈或圖片破圖）。
4. **索引完整性檢查（Warning）**：列出 `content/articles/` 與 `content/wiki/` 中尚未被 `content/index.md` 連結到的**已發佈**（`draft: false`）文章。
5. **命名規範、孤兒頁與標籤總覽（Info/Warning）**：檢查 `content/articles/` 與 `content/wiki/` 檔名是否符合英文小寫 kebab-case；列出沒有任何入站連結的頁面、全站標籤統計（標記未符合小寫 kebab-case 的標籤）以及目前仍為 `draft: true` 的文章清單。

---

## 6. 已由設計者代為拍板的預設決定（請核對）

以下細節在對話中未特別指定，或經審查後已修正為更安全穩定的預設做法，若你想調整可隨時修改：
1. **Obsidian Vault 根目錄設為 `content/`**：讓 Obsidian 左側檔案樹完全不出現 Quartz 程式碼，且 Obsidian 與 Quartz 路徑根目錄 1:1 一致（`content/raw/` 同時受 `.gitignore` 與 Quartz `ignorePatterns` 雙重保護，絕不外流）。
2. **附件採相對目錄 `./assets`**：在 `raw/` 貼截圖只會存到本機私密的 `raw/assets/`，不會意外進公開 Repo；在 `articles/` 或 `wiki/` 貼圖才進公開附件。
3. **兩階段 `Ingest` + `Publish` 工作流**：AI 收錄草稿（`draft: true`）時暫不動 `content/index.md` 與已發佈文章，確保 `main` 分支隨時可安全部署不斷鏈；審查完要上線時再透過 `Publish`（或手動改 `draft: false`）發佈並補齊索引。
4. **原生 Obsidian 連結相容**：一律使用 `[[檔名]]` 或 `[[檔名|顯示文字]]`，禁用原生 Obsidian 不支援的裸別名 `[[別名]]`，並由 `wiki-lint.ps1` 自動把關。
5. **建置與預覽策略**：以 **GitHub Actions 自動建置並部署至 GitHub Pages** 為主（本機免裝 Node.js 即可完整運作）；同時完整保留 Quartz v4 專案檔，日後若裝了 Node.js 22+ 即可執行 `npx quartz build --serve` 做本機網頁預覽。
6. **本地審查腳本語言**：採純 **PowerShell 5.1**（`scripts/wiki-lint.ps1`），因本機無 Node/Python，PowerShell 可零安裝直接執行。
7. **Git 預設分支**：採用 **`main`**（而非 Quartz 上游預設的 `v4`），與現代 GitHub Repo 及 GitHub Pages 習慣一致。
8. **網站名稱與網址占位值**：先設為 `My LLM Wiki` 與 `<your-github-username>.github.io/<your-repo-name>`，建置完成後於 `quartz.config.ts` 修改兩行即可對應你的實際 Repo。
9. **範例起步內容**：建立 1 份首頁總索引（`content/index.md`）、1 篇範例部落格文章（`content/articles/`）、與 1 篇範例概念頁（`content/wiki/`），直接示範標籤、雙向 `[[引用]]` 與 `draft` 欄位用法，方便立刻在 Obsidian 開啟體驗。

---

## 7. 留待實作階段決定的細節（Left to the Builder）

- Clone 官方 `jackyzha0/quartz`（`v4` 分支）後需移除上游 `.git` 與範例內容，並檢視實際下載到的 `quartz.config.ts` / `quartz.layout.ts` / `package.json` 結構，確保設定檔 API 與該版本 100% 相符（不憑記憶硬寫過時 API）。
- `quartz.config.ts` 內的字型與配色細節（確保繁體中文顯示清晰、支援淺色/深色主題）。
- `scripts/wiki-lint.ps1` 內部正則表達式與程式碼區塊（fenced code / inline code）忽略邏輯的實作細節與測試案例。
- `README.md` 的操作步驟排版（包含首次推送到 GitHub 並在 Settings → Pages 選擇 GitHub Actions 的圖文式說明）。
