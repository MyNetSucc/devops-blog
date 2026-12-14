# DevOps 學習歷程部落格（Obsidian + LLM Wiki + Quartz v4）

這是一個以 **Obsidian 本地編輯審查 + LLM Wiki 知識圖譜維護 + Quartz v4 靜態網站 + GitHub Pages 自動部署** 打造的個人部落格框架。

核心理念：**你專注寫下學習與想法，AI 協助整理標籤與雙向 `[[引用]]`，在本地 Obsidian 審查完成後 `git push`，GitHub Actions 自動編譯成網頁發佈上線。**

---

## 目錄結構總覽

```text
DevOps/
├── .github/workflows/deploy.yml   # Push 到 main 自動編譯 Quartz 並發佈到 GitHub Pages
├── content/                       # 【Obsidian 開啟這個資料夾作為 Vault】
│   ├── .obsidian/                 # 預先調校好的 Obsidian 設定（不含個人視窗暫存）
│   ├── raw/                       # 本機私密草稿區（.gitignore + Quartz 雙重排除，永不上傳）
│   ├── templates/                 # Obsidian 範本（article.md / concept.md，不發佈）
│   ├── index.md                   # 部落格首頁 + LLM Wiki 總目錄（MOC）
│   ├── articles/                  # 部落格正式文章（英文小寫 kebab-case 檔名）
│   ├── wiki/                      # 常青概念頁（供文章互相 [[引用]]）
│   └── assets/                    # 公開文章使用的圖片與附件
├── scripts/
│   ├── wiki-lint.ps1              # Windows PowerShell 本地體檢腳本（免裝 Node/Python）
│   └── test-wiki-lint.ps1         # 體檢腳本自動化測試（9 項回歸測試）
├── AGENTS.md                      # AI 代理人標準作業手冊（Ingest / Publish / Query / Lint）
├── WIKI_SCHEMA.md                 # 知識庫規範（Frontmatter、命名、標籤、引用規則）
├── wiki-log.md                    # AI 維護日誌（僅追加）
├── quartz.config.ts               # Quartz v4 網站設定（站名、語系、網址、外掛）
├── quartz.layout.ts               # Quartz v4 網頁版面（導覽、搜尋、圖譜、反向連結）
└── quartz/                        # Quartz v4 核心引擎（請勿手動修改）
```

---

## 一、在 Obsidian 開啟並操作這個部落格（新手教學）

### 1. 開啟 Vault（只需做一次）
1. 啟動電腦裡的 **Obsidian**。
2. 選擇 **「開啟資料夾作為保管庫（Open folder as vault）」**。
3. 選擇 **`C:\Users\you\Downloads\DevOps\content`**（注意`you`是你的帳號，而裡面的 `content` 資料夾，不是外層 `DevOps`！這樣左側檔案樹完全不會出現程式碼雜檔）。

### 2. 介面已預先幫你設定好的功能
- **新增筆記（`Ctrl + N`）**：預設自動存在 `raw/` 私密草稿區，怎麼寫都不怕誤發佈。
- **直接貼上截圖（`Ctrl + V`）**：
  - 在 `raw/` 筆記裡貼圖 → 自動存到 `raw/assets/`（受 `.gitignore` 保護，不會上傳 GitHub）。
  - 在 `articles/` 或 `wiki/` 貼圖 → 自動存到對應公開 `assets/`。
- **套用文章範本**：按 `Ctrl + P` 開啟命令面板 → 輸入 `Templates: Insert template` → 選擇 `article` 或 `concept`，就會自動帶入標準 Frontmatter 與段落。
- **建立雙向引用**：輸入 `[[` 並打中文關鍵字（例如 `LLM Wiki`），從下拉選單按 Enter，Obsidian 會自動幫你插入 `[[llm-wiki|LLM Wiki 知識庫工作流]]`。
- **查看關聯圖譜與反向連結**：
  - 按 `Ctrl + G` 開啟 **關聯圖譜（Graph View）**，一眼看到文章之間的關聯星象圖。
  - 點擊右側欄位的 **反向連結（Backlinks）** 與 **標籤面板（Tags）**，審查標籤與引用結構。

---

## 二、日常寫作與 AI 協作四步驟（LLM Wiki 工作流）

1. **寫草稿（作者）**：在 Obsidian 的 `raw/` 隨手寫下課堂筆記、心得或靈感（檔名可用中文）。
2. **收錄整理（請 AI 執行 `Ingest`）**：
   > 常用指令範例：「請依照 `AGENTS.md` 對 `content/raw/我的筆記.md` 執行 Ingest，整理成文章草稿。」
   - AI 會轉成英文小寫 kebab-case 檔名放進 `content/articles/`、搬移截圖到 `content/assets/`、套用既有標籤與出站引用，並保持 `draft: true`（不動首頁與既有公開頁）。
3. **本地審查與體檢（作者）**：
   - 在 Obsidian 閱讀文章並檢視關聯圖譜，自由修改文字。
   - 在專案根目錄執行本地體檢腳本確認零錯誤：
     ```powershell
     powershell -ExecutionPolicy Bypass -File .\scripts\wiki-lint.ps1
     ```
4. **正式發佈與推送（`Publish` + `git push`）**：
   > 常用指令範例：「我審查完了，請執行 Publish 發佈 `content/articles/xxx.md`。」
   - AI 會把 `draft: true` 改成 `draft: false`、補進 `content/index.md` 並重跑 `wiki-lint.ps1`。
   - 接著推送上 GitHub 即可自動更新網站：
     ```powershell
     git add content/ WIKI_SCHEMA.md wiki-log.md
     git commit -m "docs: 發佈新文章"
     git push
     ```

---

## 三、首次啟用 GitHub Pages（只需設定一次）

1. 確認 `quartz.config.ts` 頂部的兩項設定已更新為你的實際資訊：
   - `pageTitle`：你的部落格名稱
   - `baseUrl`：`<你的GitHub帳號>.github.io/ckc102-devops-blog`（不要加 `https://`）
2. 將程式碼推送到 GitHub 公開 Repo `ckc102-devops-blog` 的 `main` 分支。
3. 前往 GitHub Repo 頁面 → **Settings** → 左側選單 **Pages**。
4. 在 **Build and deployment** → **Source** 下拉選單改選 **`GitHub Actions`**。
5. 切到上方 **Actions** 分頁，等待 `Deploy Quartz site to GitHub Pages` 綠燈完成，即可開啟你的線上部落格：`https://<你的GitHub帳號>.github.io/ckc102-devops-blog/`。

---

## 四、選配：本機即時預覽 Quartz 最終網頁

平時在 Obsidian 審查 Markdown 加上 `wiki-lint.ps1` 體檢就已足夠；若未來想在本機直接看到 Quartz 編譯後的最終 HTML 畫面：
1. 安裝 **Node.js 22 LTS**（[nodejs.org](https://nodejs.org/)）。
2. 在專案根目錄 `C:\Users\TMP-214\Downloads\DevOps` 執行：
   ```powershell
   npm ci
   npx quartz build --serve
   ```
3. 打開瀏覽器前往 `http://localhost:8080` 即可即時預覽。
