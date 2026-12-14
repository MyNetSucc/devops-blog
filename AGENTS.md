# AI 代理人操作手冊（`AGENTS.md`）

本專案採用 **Obsidian + LLM Wiki + Quartz v4 + GitHub Pages** 單一 Repo 架構。凡是協助作者整理文章、維護知識圖譜或審查網站的 AI 代理人，動手前必須先閱讀 `WIKI_SCHEMA.md` 並嚴格執行下列 SOP。

---

## 絕對不可違反的紅線

1. **不得修改 `quartz/` 核心引擎程式碼**（僅可調整 `quartz.config.ts`、`quartz.layout.ts`）。
2. **不得將 `content/raw/` 內任何私人筆記或 `content/raw/assets/` 圖片加入 Git**（`content/raw/README.md` 除外）。
3. **不得在 `draft: false` 的已發佈頁面中連結到 `draft: true` 頁面或 `raw/`**。
4. **不得使用裸別名 `[[別名]]`**，所有內部引用一律寫成 `[[slug]]` 或 `[[slug|中文顯示文字]]`。
5. **收錄（Ingest）與發佈（Publish）必須分開執行**：未經作者審查確認，不可擅自將草稿改為 `draft: false`。

---

## 四大標準作業流程（Operations）

### 1. 收錄與整理（`Ingest`）
**觸發時機**：作者在 `content/raw/` 寫完筆記，或請 AI 整理一篇初稿。

執行步驟：
1. 讀取 `content/raw/` 的來源筆記與 `WIKI_SCHEMA.md`、`content/index.md`。
2. 決定英文小寫 kebab-case 檔名（例如 `content/articles/<slug>.md`），確認與既有 `articles/`、`wiki/` 無重名。
3. 補齊標準 YAML Frontmatter（`title`、`description`、`date`、`updated`、`type`、`tags`、`draft: true`、`aliases`），優先使用 `WIKI_SCHEMA.md` 已核准標籤。
4. **附件遷移**：若來源筆記引用了 `raw/assets/` 內的圖片，將引用到的圖片複製到 `content/assets/` 並更新文章內的 `![[...]]` 嵌入語法（不可指向 `raw/assets/`）。
5. **出站引用**：在**新草稿內部**補上指向既有已發佈文章/概念頁的 `[[slug|顯示文字]]` 與 `## 相關閱讀` 區塊。
6. 若需要新概念頁，於 `content/wiki/<concept-slug>.md` 建立 `type: concept` 且 **`draft: true`** 的草稿頁。
7. **暫不修改 `content/index.md` 與任何既有 `draft: false` 頁面**（確保 `main` 分支隨時可安全部署不斷鏈）。
8. 在 `wiki-log.md` 追加一筆 `INGEST` 紀錄，並提醒作者在 Obsidian 打開審查。

### 2. 正式發佈（`Publish`）
**觸發時機**：作者在 Obsidian 審查完成，指示發佈指定文章或概念頁。

執行步驟：
1. 將目標文章及隨同上架的新概念頁改為 `draft: false`，更新 `updated` 日期。
2. 在 `content/index.md` 對應分類補上 `[[slug|文章標題]]` 條目與簡短說明。
3. 視需要在既有相關已發佈文章的「相關閱讀」補上入站 `[[slug|顯示文字]]` 引用。
4. 執行本地審查腳本確認零錯誤：
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\wiki-lint.ps1
   ```
5. 在 `wiki-log.md` 追加一筆 `PUBLISH` 紀錄，並告知作者可以執行 `git add`、`git commit`、`git push` 上線。

### 3. 查詢與綜合（`Query`）
**觸發時機**：作者想根據既有部落格/Wiki 回答問題、找舊資料或盤點主題缺口。

執行步驟：
1. 先閱讀 `content/index.md` 掌握全站目錄，再深入閱讀相關的 `content/articles/` 與 `content/wiki/` 檔案。
2. 回答時引用具體頁面名稱 `[[slug|標題]]`，若有值得沉澱的新洞見，可建議存成 `content/raw/` 草稿或新概念頁。

### 4. 審查與健檢（`Lint`）
**觸發時機**：發佈前檢查，或定期維護知識庫健康度。

執行步驟：
1. 先執行自動化體檢：
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\wiki-lint.ps1
   ```
2. 優先修復所有 `ERRORS`（斷鏈、裸別名、缺必填欄位、已發佈頁誤連草稿/raw、重複檔名）。
3. 檢視 `WARNINGS`（非 kebab-case 檔名、未列入 `index.md` 的已發佈頁、孤兒頁、非規範標籤）與語意一致性（過時內容、可抽成概念頁的重複主題）。
4. 將健檢結果與修正項目記錄於 `wiki-log.md`（類型 `LINT`）。
