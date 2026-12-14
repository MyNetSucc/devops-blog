# Obsidian + LLM Wiki + Quartz v4 個人部落格實作計畫（白話架構版）

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal（我們要做出什麼）：** 在 `C:\Users\TMP-214\Downloads\DevOps` 建立一整套「你專注寫作、AI 幫你管理標籤與互相引用、本地用 Obsidian 審查、一推上 GitHub 就自動變成網站」的個人部落格，並帶你實際開啟 Obsidian 上手操作。

**Architecture（整體怎麼運作）：** 採用**方案 A（單一資料夾整合架構）**。整個 `DevOps` 資料夾就是一個 Git 專案，裡面放了「把筆記轉成網頁的引擎（Quartz v4）」和「給 AI 看的工作規則書（`AGENTS.md`、`WIKI_SCHEMA.md`）」。其中 `content/` 子資料夾同時是**你在 Obsidian 打開的筆記庫**，也是**網站要公開的文章區**；你的私密草稿則放在 `content/raw/`，加上雙重防護鎖（Git 不上傳、Quartz 不打包），絕不會外流。

**Tech Stack（使用的工具）：** Quartz v4（Markdown 轉網頁框架）、Obsidian（本地筆記與審查軟體）、Git 2.56（版本管理）、Windows PowerShell 5.1（Windows 內建腳本工具）、GitHub Actions + GitHub Pages（免費自動建置與網站託管）。

**Spec（對應設計文件）：** `docs/superpowers/specs/2026-12-14-llm-wiki-quartz-blog-design.md`

---

## 專有名詞白話對照表（Glossary）

如果下面計畫裡看到不熟的詞，隨時可以回來對照這裡：

| 專有名詞 | 白話意思 | 在你的部落格裡扮演什麼角色？ |
|----------|----------|------------------------------|
| **Repo（Repository）** | 程式碼與文章的「專案倉庫」 | 你的 `DevOps` 資料夾對應到 GitHub 上的一個專案倉庫。 |
| **Branch（分支）/ `main`** | 專案的「主線版本」 | `main` 是正式主線；只要把修改推（`push`）上 `main`，網站就會自動更新。 |
| **`.gitignore`** | Git 的「忽略名單」 | 寫在裡面的檔案 Git 會假裝沒看到，永遠不會被上傳到 GitHub（用來鎖住私密草稿 `content/raw/`）。 |
| **Vault（筆記庫）** | Obsidian 打開的「資料夾」 | 你在 Obsidian 裡開啟 `DevOps\content\`，它就是你的筆記庫。 |
| **Frontmatter（YAML 檔頭）** | 文章最上面用 `---` 包起來的「身分證」 | 記錄這篇文章的標題、日期、標籤、是不是草稿（`draft: true/false`）、別名等資訊。 |
| **Slug / kebab-case** | 網址用的「英文小寫短名字」，單字間用 `-` 連接 | 例如 `llm-wiki-workflow.md`，讓公開網址乾淨短小（像 `/articles/llm-wiki-workflow`），不會變成亂碼。 |
| **Wikilink（雙向連結）** | 用 `[[檔名|顯示名稱]]` 串連兩篇文章 | 在 Obsidian 點了就能跳轉，Quartz 轉成網頁後也會自動變成超連結。 |
| **裸別名（Bare Alias）** | 只寫 `[[中文別名]]` 而沒寫真實檔名 | 原生 Obsidian 看不懂這種寫法（點下去會誤開空白檔），所以我們規定一定要寫成 `[[英文檔名|中文顯示名]]`。 |
| **Backlinks（反向連結）** | 「有哪幾篇文章引用了我」的清單 | 不用自己手動記，Obsidian 和 Quartz 網站右側都會自動列出來。 |
| **Graph View（關聯圖譜）** | 把文章與引用畫成一張「星象關係圖」 | 讓你在 Obsidian 和網站上都能一眼看出知識之間的關聯。 |
| **MOC（Map of Content）** | 知識庫的「總目錄導覽頁」 | 就是你的首頁 `content/index.md`，整理所有文章與概念頁的入口。 |
| **Ingest / Publish / Query / Lint** | LLM Wiki 的四種 AI 工作指令 | **Ingest**＝收錄整理草稿；**Publish**＝正式上架並補索引；**Query**＝查知識庫回答問題；**Lint**＝自動體檢抓錯誤。 |
| **GitHub Actions / Pages** | GitHub 免費的「自動工廠」與「免費網站空間」 | 你把 Markdown 推上去，Actions 自動幫你轉成 HTML 網頁，再放到 Pages 讓大家瀏覽。 |
| **TDD（測試驅動開發）** | 先寫「考卷（測試）」，再寫程式讓考卷全對 | 用在我們的審查腳本上，確保腳本真的抓得出斷鏈、不會誤報。 |
| **UTF-8 / CRLF** | 文字檔的「編碼」與「換行符號」 | 繁體中文需要 UTF-8 才不會亂碼；Windows 的換行叫 CRLF，腳本要特別處理才不會讀錯。 |

---

## Global Constraints（全專案一定要守住的底線）

- 專案根目錄：`C:\Users\TMP-214\Downloads\DevOps`，Git 預設分支為 `main`。
- 本機工具限制：僅依賴 `git` 與 Windows PowerShell 5.1（不要求本機安裝 `node`、`npm`、`python`、`gh`）。
- Obsidian Vault 根目錄為 `content/`，與 Quartz 內容根目錄 1:1 對齊（兩邊看到的是同一個起點，路徑永遠不會錯亂）。
- 隱私保護：`content/raw/*`（含草稿貼圖 `content/raw/assets/`）必須同時受 `.gitignore`（保留 `!content/raw/README.md`）與 Quartz `ignorePatterns` 雙重隔離。
- 檔案命名：`content/articles/` 與 `content/wiki/` 內 Markdown 一律使用英文小寫 kebab-case（`^[a-z0-9]+(-[a-z0-9]+)*\.md$`）。
- 連結規則：一律使用原生 Obsidian 相容的 `[[slug]]` 或 `[[slug|顯示文字]]`，禁止裸別名 `[[別名]]`，禁止已發佈頁（`draft: false`）連結 `draft: true` 或 `raw/`。
- Quartz 保護：不修改 `quartz/` 核心引擎程式碼，只編輯設定檔 `quartz.config.ts` 與 `quartz.layout.ts`，並依實際下載的 Quartz v4 版本 API 撰寫。

## Review Focus（最容易踩坑、所以我們會特別測試的 5 個地雷）

1. **Windows 舊版 PowerShell 讀繁體中文變亂碼**：PowerShell 5.1 預設不會用 UTF-8 讀檔，容易把中文變亂碼；實作時改用明確 UTF-8 讀檔，並在 Task 4 用中文檔案實測。
2. **文章裡「示範語法」被誤判成斷鏈**：如果文章教別人怎麼寫 `` `[[範例]]` ``，檢查腳本不該把它當成壞連結；Task 4 會實測忽略程式碼區塊。
3. **帶章節或圖片寬度的 Obsidian 語法**：像 `[[slug#章節|文字]]`、`[[slug#^id]]`、`![[pic.png|400]]` 都是合法語法，腳本必須剝掉後面的 `#`、`^`、`|` 再檢查檔案是否存在；Task 4 實測覆蓋。
4. **Windows 換行符號（CRLF）造成 Frontmatter 讀取失敗**：Obsidian 在 Windows 存檔可能帶 `\r\n`，解析器必須同時相容 `\r\n` 與 `\n`；Task 4 實測覆蓋。
5. **草稿資料夾裡的子資料夾圖片外洩**：確保 `.gitignore` 不只擋住 `content/raw/` 第一層檔案，連 `content/raw/assets/截圖.png` 也能確實擋住；Task 1 會用 `git check-ignore` 實測。

---

### Task 1: Quartz v4 骨架初始化、Git 設定與 GitHub Pages 自動部署

> **白話說明：這一步在做什麼？為什麼需要它？**
> 這一步就像「**蓋房子的鋼骨結構 + 裝好自動發佈輸送帶**」。我們會把官方 Quartz v4 的網站轉檔引擎放進 `DevOps` 資料夾，調整成繁體中文與 Obsidian 相容設定，建立「不要上傳私密草稿」的 `.gitignore` 防護網，並寫好 GitHub Actions 自動化腳本——以後你只要推上 GitHub，GitHub 就會自己幫你把 Markdown 轉成漂亮網頁上架，完全不用在本機手動編譯。

**Files（會建立或修改的檔案）：**
- Create/Import: Quartz v4 官方核心引擎（`quartz/`、`package.json`、`package-lock.json`、`tsconfig.json`、`quartz.config.ts`、`quartz.layout.ts` 等）
- Modify:
  - `quartz.config.ts`（網站大腦：站名、語系、網址、忽略資料夾、草稿過濾器）
  - `quartz.layout.ts`（網站版面：左邊放搜尋與目錄、右邊放關聯圖譜與反向連結）
  - `.gitignore`（Git 忽略名單：擋住私密草稿與暫存檔）
- Create:
  - `.github/workflows/deploy.yml`（GitHub 自動工廠設定檔：負責編譯 Quartz 並發佈到 GitHub Pages）

**Interfaces（與前後任務的銜接）：**
- Consumes（輸入）：官方 `jackyzha0/quartz`（`v4` 分支）。
- Produces（輸出）：初始化於 `main` 分支的乾淨 Git Repo、已設定好繁體中文與隱私隔離規則的 Quartz v4 專案，以及自動部署 workflow。

- [ ] **Step 1: 下載官方 Quartz v4 骨架並放進 `DevOps`**
  - 用 `git clone --depth 1 -b v4 https://github.com/jackyzha0/quartz.git` 下載到暫存區，把網站引擎檔案複製到 `C:\Users\TMP-214\Downloads\DevOps`（跳過官方原本的 `.git/` 與範例文件，保留我們的 `docs/superpowers/` 設計與計畫文件）。

- [ ] **Step 2: 建立你自己的 Git 倉庫（`main` 分支）並核對 Quartz 設定格式**
  - 在 `DevOps` 執行 `git init -b main` 建立全新版本紀錄。
  - 實際讀取剛下載的 `quartz.config.ts`、`quartz.layout.ts`、`package.json`，確認最新版 Quartz 的設定欄位名稱完全正確，不憑印象亂寫。

- [ ] **Step 3: 設定 `.gitignore`（上好私密草稿防護鎖）**
  - 加入規則：忽略 `node_modules/`、`public/`、`.quartz-cache/`（編譯暫存檔）；忽略 `content/raw/*` 但保留 `!content/raw/README.md`（鎖住所有私密草稿與截圖）；忽略 `content/.obsidian/workspace.json` 等視窗位置暫存檔（避免每次點開 Obsidian 就多一堆無意義改動）。

- [ ] **Step 4: 設定 `quartz.config.ts` 與 `quartz.layout.ts`（客製化繁中部落格）**
  - `quartz.config.ts`：設定站名占位 `My LLM Wiki`、繁體中文 `zh-TW`、網址占位 `your-username.github.io/your-repo`（檔頭附繁中說明，推上 GitHub 前改兩行即可）、`ignorePatterns: ["private", "raw", "templates", ".obsidian"]`，並確認啟用 `RemoveDrafts()`（隱藏草稿）、`ObsidianFlavoredMarkdown` 與 `CrawlLinks({ markdownLinkResolution: "shortest" })`（讓 Obsidian 短連結在網頁正常運作）。
  - `quartz.layout.ts`：左側欄放站名、搜尋、暗黑模式切換與資料夾導覽（Explorer）；右側欄放關聯圖譜（Graph）、文章目錄（TableOfContents）與反向連結（Backlinks）。

- [ ] **Step 5: 建立 `.github/workflows/deploy.yml`（自動發佈到 GitHub Pages）**
  - 設定當 `main` 分支有新推送（或手動觸發）時，GitHub 雲端機器（Node.js 22）自動執行 `npm ci` → `npx quartz build` → 上傳並部署到 GitHub Pages。

- [ ] **Step 6: 驗證防護鎖真的有效**
  - 執行：
    ```powershell
    git check-ignore -v content/raw/secret.md content/raw/assets/shot.png content/.obsidian/workspace.json
    git check-ignore -v content/raw/README.md content/.obsidian/app.json
    ```
  - 預期結果：第一行 3 個檔案都確實被擋住（不會上傳）；第二行 2 個設定/說明檔不會被擋住（正常受版控保護）。

- [ ] **Step 7: 存檔提交（Commit Task 1）**
  - 將 Task 1 所有檔案提交到 `main` 分支作為第一個乾淨存檔點。

---

### Task 2: Obsidian Vault 設定（`content/.obsidian/`）、範本與本機草稿區

> **白話說明：這一步在做什麼？為什麼需要它？**
> 這一步是幫你「**把書房（Obsidian）佈置到一打開就順手**」。我們會預先寫好 Obsidian 的設定檔放在 `content/.obsidian/`，這樣你等一下打開 `DevOps\content\` 時，Obsidian 就自動設定好：
> - 截圖會自動存到該資料夾的 `./assets`（寫草稿時截圖進 `raw/assets/` 不外流，寫正式文時進公開區）。
> - 按快捷鍵開新筆記會預設落入 `raw/` 草稿區，不怕手滑直接發佈。
> - 連結格式預設就是 Quartz 最相容的 `[[短連結]]`。
> - 幫你準備好「部落格文章」與「Wiki 概念頁」兩張空白範本，以後按一下就能套用標準格式。

**Files（會建立的檔案）：**
- Create: `content/.obsidian/app.json`（Obsidian 核心行為設定）
- Create: `content/.obsidian/core-plugins.json`（啟用圖譜、反向連結、標籤面板、範本等內建外掛）
- Create: `content/.obsidian/templates.json`（告訴 Obsidian 範本放在 `templates/`）
- Create: `content/raw/README.md`（草稿區說明卡）與本機 `content/raw/assets/` 資料夾
- Create: `content/templates/article.md`（部落格文章範本，預設 `draft: true`）
- Create: `content/templates/concept.md`（Wiki 概念頁範本）
- Create: `content/assets/.gitkeep`（保留公開圖片資料夾）

**Interfaces（與前後任務的銜接）：**
- Consumes（輸入）：Task 1 的 `.gitignore` 與 Quartz `ignorePatterns`。
- Produces（輸出）：可以直接在 Obsidian 打開的完整 Vault（`DevOps\content\`）與標準筆記範本。

- [ ] **Step 1: 建立 `content/.obsidian/` 三份設定檔**
  - `app.json`：`useMarkdownLinks: false`、`newLinkFormat: "shortest"`、`attachmentFolderPath: "./assets"`、`newFileLocation: "folder"`、`newFileFolderPath: "raw"`、`userIgnoreFilters: ["templates"]`。
  - `core-plugins.json`：開啟檔案樹、全域搜尋、快速切換、關聯圖譜（Graph）、反向連結（Backlinks）、出站連結、標籤面板、預覽、範本、大綱、字數統計。
  - `templates.json`：指定範本目錄為 `templates`，日期格式 `YYYY-MM-DD`。

- [ ] **Step 2: 建立本機草稿區 `content/raw/` 與兩份筆記範本 `content/templates/`**
  - `content/raw/README.md` 提醒草稿區用途，並建立本機 `content/raw/assets/`。
  - `content/templates/article.md` 與 `content/templates/concept.md` 內建標準 YAML 檔頭（預設 `draft: true`）與「相關閱讀」段落。
  - 建立 `content/assets/.gitkeep`。

- [ ] **Step 3: 驗證 JSON 格式與關鍵設定值**
  - 用 PowerShell `ConvertFrom-Json` 檢查 3 份設定檔沒有語法錯誤，且 `attachmentFolderPath`、`newLinkFormat`、`useMarkdownLinks`、`newFileFolderPath` 皆符合設計。

- [ ] **Step 4: 存檔提交（Commit Task 2）**
  - 提交 `content/.obsidian/`、`content/raw/README.md`、`content/templates/`、`content/assets/.gitkeep`。

---

### Task 3: LLM Wiki 規範、AI 操作手冊與範例起步內容

> **白話說明：這一步在做什麼？為什麼需要它？**
> 這一步是「**寫給 AI 助理的員工手冊 + 放上第一批樣品屋文章**」。
> - `WIKI_SCHEMA.md` 規定了標籤怎麼分類、檔名怎麼取（英文小寫 kebab-case）、引用怎麼寫——以後不管是哪個 AI 幫你整理文章，都會照同一套規矩走，不會越寫越亂。
> - `AGENTS.md` 明確告訴 AI 聽到你說「收錄這篇（Ingest）」、「發佈這篇（Publish）」、「審查知識庫（Lint）」時，每一步該改哪些檔、哪些檔不能碰。
> - 同時放進 1 份首頁總目錄、1 篇範例文章、1 篇範例概念頁，讓你等一下打開 Obsidian 就能直接看到「標籤 + 雙向引用 + 關聯圖譜」活起來的樣子！

**Files（會建立的檔案）：**
- Create: `WIKI_SCHEMA.md`（知識庫的格式與分類規矩）
- Create: `AGENTS.md`（給 AI 執行的標準作業流程 SOP）
- Create: `wiki-log.md`（AI 每次收錄、發佈、審查的流水帳紀錄）
- Create: `content/index.md`（部落格首頁 + 總目錄 MOC）
- Create: `content/articles/welcome-to-llm-wiki.md`（範例部落格文章）
- Create: `content/wiki/llm-wiki.md`（範例 Wiki 概念頁，與範例文章互相引用）

**Interfaces（與前後任務的銜接）：**
- Consumes（輸入）：Task 2 的資料夾結構與範本格式。
- Produces（輸出）：完整的 AI 維護規則與互相串連的範例內容庫。

- [ ] **Step 1: 建立 `WIKI_SCHEMA.md`（知識庫規範書）**
  - 明訂 Frontmatter 欄位、英文小寫 kebab-case 命名規則、受控標籤清單（先提供 `ai/llm-wiki`、`devops/github-pages`、`devops/ci-cd`、`tools/obsidian`、`tools/quartz`、`notes/workflow` 作為起步分類）、以及原生 Obsidian `[[slug|中文顯示名]]` 與禁連草稿規則。

- [ ] **Step 2: 建立 `AGENTS.md`（AI SOP 手冊）與 `wiki-log.md`（維護日誌）**
  - 寫清楚 4 種指令流程：
    1. **Ingest（收錄整理）**：讀 `content/raw/` 草稿 → 轉英文 kebab-case 檔名並補標籤與出站引用 → 搬移引用到的 `raw/assets/` 圖片到 `content/assets/` → 保持 `draft: true`、不動首頁 `index.md` 與已發佈頁 → 寫紀錄到 `wiki-log.md`。
    2. **Publish（正式發佈）**：改 `draft: false` → 補進 `content/index.md` 與相關文章連結 → 跑 `wiki-lint.ps1` 確認零錯誤 → 寫紀錄到 `wiki-log.md`。
    3. **Query（查詢綜合）**：依知識庫內容回答問題或彙整新知識。
    4. **Lint（體檢審查）**：跑 `wiki-lint.ps1` 並做語意檢查。
  - 建立 `wiki-log.md` 寫入第一筆初始化紀錄。

- [ ] **Step 3: 建立 3 份範例起步內容**
  - `content/index.md`（首頁總目錄，`type: moc`, `draft: false`）：連到範例文章與概念頁。
  - `content/articles/welcome-to-llm-wiki.md`（範例文章，`draft: false`）：介紹這套寫作與審查流程，並用 `[[llm-wiki|LLM Wiki]]` 引用概念頁。
  - `content/wiki/llm-wiki.md`（範例概念頁，`draft: false`）：介紹 LLM Wiki 概念，並反向引用 `[[welcome-to-llm-wiki|開始使用 Obsidian + LLM Wiki + Quartz 部落格]]`。

- [ ] **Step 4: 存檔提交（Commit Task 3）**
  - 提交 `WIKI_SCHEMA.md`、`AGENTS.md`、`wiki-log.md` 與 3 份範例內容。

---

### Task 4: Windows PowerShell 本地審查腳本（`scripts/wiki-lint.ps1`）與自動化測試

> **白話說明：這一步在做什麼？為什麼需要它？**
> 這一步是幫你做一台「**發佈前自動體檢機**」。每次推上 GitHub 前跑一下 `.\scripts\wiki-lint.ps1`，不用裝任何額外軟體（Windows 內建 PowerShell 就能跑），它會在 1 秒內自動幫你掃描所有文章，抓出：
> - 連結有沒有指向不存在的文章（斷鏈）？
> - 有沒有不小心寫了 Obsidian 看不懂的裸別名 `[[別名]]`？
> - 已公開的文章有沒有不小心引用到私密草稿 `raw/` 或 `draft: true`（這會害線上網站破圖斷鏈）？
> - 有沒有忘記填標題/日期/標籤、檔名沒用英文小寫、或發佈了卻忘了加進首頁目錄？
>
> 為了確保這台體檢機本身不會誤判或漏抓，我們先寫一份 9 題自動化考卷（`test-wiki-lint.ps1`），確認體檢機 9 題全過才算完工。

**Files（會建立的檔案）：**
- Create: `scripts/test-wiki-lint.ps1`（9 題自動化測試考卷，用來驗證體檢機準不準）
- Create: `scripts/wiki-lint.ps1`（正式本地審查腳本）

**Interfaces（與前後任務的銜接）：**
- Consumes（輸入）：Task 3 定義的資料夾結構與 `WIKI_SCHEMA.md` 規則。
- Produces（輸出）：可獨立執行的 `scripts/wiki-lint.ps1`（接受 `-ContentDir` 參數；無阻斷錯誤回傳 `0`，有錯誤回傳 `1`）與回歸測試 `scripts/test-wiki-lint.ps1`。

- [ ] **Step 1: 先寫自動化測試腳本 `scripts/test-wiki-lint.ps1`（先出考卷）**
  - 在暫存資料夾建立模擬文章，驗證 9 種情境：
    1. 正常文章（含無 BOM UTF-8 中文、`[[slug|中文#章節]]`、`![[pic.png|400]]`、Windows CRLF 換行）→ 通過（exit `0`）。
    2. 缺少 Frontmatter 或缺必填欄位 → 報錯（exit `1`）。
    3. 斷鏈 `[[does-not-exist]]` → 報錯（exit `1`）。
    4. 裸別名 `[[知識庫工作流]]` → 報錯（exit `1`）並提示改成 `[[llm-wiki|知識庫工作流]]`。
    5. 已發佈文章引用 `draft: true`、`raw/` 或 `raw/assets/` → 報錯（exit `1`）。
    6. `articles/` 與 `wiki/` 出現重複檔名 → 報錯（exit `1`）。
    7. 程式碼區塊內的假連結（`` `[[not-a-link]]` `` 或 `` ``` ``）→ 忽略不誤報（exit `0`）。
    8. 非英文 kebab-case 檔名、孤兒頁、未進 `index.md` 的已發佈頁、大寫不合規標籤 → 印出清楚警告（exit `0`）。
    9. 草稿（`draft: true`）未列入 `index.md` → 不應誤報遺漏索引，只列於草稿清單（exit `0`）。

- [ ] **Step 2: 先跑一次測試確認紅燈**
  - 執行 `powershell -ExecutionPolicy Bypass -File .\scripts\test-wiki-lint.ps1`，確認因主腳本還沒寫而失敗（驗證測試有效）。

- [ ] **Step 3: 實作 `scripts/wiki-lint.ps1`**
  - 用純 PowerShell 5.1 編寫，強制以 UTF-8 讀檔、支援 CRLF/LF、排除程式碼區塊後解析所有 `[[wikilinks]]` 與 `![[embeds]]`，完成 5 大審查項目並分區輸出（`ERRORS`、`WARNINGS`、`DRAFTS`、`TAGS`、`SUMMARY`）。

- [ ] **Step 4: 執行測試與實戰驗證**
  - 執行：
    ```powershell
    powershell -ExecutionPolicy Bypass -File .\scripts\test-wiki-lint.ps1
    powershell -ExecutionPolicy Bypass -File .\scripts\wiki-lint.ps1
    ```
  - 預期結果：9 題測試全部 PASS；對我們真正的 `content/` 執行也回傳 `0 errors, 0 warnings`（exit `0`）。

- [ ] **Step 5: 存檔提交（Commit Task 4）**
  - 提交 `scripts/wiki-lint.ps1` 與 `scripts/test-wiki-lint.ps1`。

---

### Task 5: 操作手冊（`README.md`）、最終驗證與啟動 Obsidian 帶你操作

> **白話說明：這一步在做什麼？為什麼需要它？**
> 這一步是「**交屋 + 現場帶看教學**」。我會把所有常用指令（怎麼開 Obsidian、怎麼請 AI 整理、怎麼審查、怎麼第一次推上 GitHub 開啟 GitHub Pages）寫成一份繁體中文 `README.md` 放在專案根目錄方便你隨時查閱；做完最後總檢查後，我就直接幫你啟動電腦裡的 Obsidian，一步一步帶你操作介面、看關聯圖譜、試寫筆記！

**Files（會建立的檔案）：**
- Create: `README.md`（繁體中文完整使用手冊）

**Interfaces（與前後任務的銜接）：**
- Consumes（輸入）：Tasks 1–4 建置完成的整個專案。
- Produces（輸出）：中文操作手冊、乾淨提交的 Git 專案，以及已啟動準備好教學的 Obsidian。

- [ ] **Step 1: 撰寫繁體中文 `README.md`**
  - 收錄：如何用 Obsidian 開啟 `DevOps\content\`、日常寫作 4 步驟、AI 常用提示詞範本、首次建立 GitHub Repo 與在 `Settings → Pages` 切換成 `GitHub Actions` 的步驟、修改 `quartz.config.ts` 站名與網址的位置、以及選配本機安裝 Node.js 22 預覽網頁的方式。

- [ ] **Step 2: 全專案最終驗證與提交**
  - 跑 `test-wiki-lint.ps1`、`wiki-lint.ps1` 與 `git status`，確認全部通過且 Git 工作區乾淨。

- [ ] **Step 3: 協助啟動 Obsidian 並開始互動式教學**
  - 啟動 `C:\Users\TMP-214\AppData\Local\Programs\obsidian\Obsidian.exe` 並一步步引導你開啟 `DevOps\content\` Vault、體驗範本、雙向連結、關聯圖譜與審查流程。
