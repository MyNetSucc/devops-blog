# LLM Wiki 維護日誌（`wiki-log.md`）

本檔案採**僅追加（Append-Only）**方式，依時間順記錄每一次知識庫的初始化、收錄（`INGEST`）、發佈（`PUBLISH`）與健檢（`LINT`）。

---

## 2026-12-14

- **[INIT]** 初始化 DevOps 學習歷程部落格架構（Quartz v4 + Obsidian Vault 對齊 `content/` + GitHub Pages 自動部署）。
  - 建立規範文件：`WIKI_SCHEMA.md`、`AGENTS.md`、`wiki-log.md`
  - 建立起步內容：`content/index.md`、`content/articles/welcome-to-llm-wiki.md`、`content/wiki/llm-wiki.md`
- **[PUBLISH]** 發佈實作紀錄文章 `content/articles/devops-blog-setup-and-git-walkthrough.md`（涵蓋主題一框架建置與主題二 Git 上傳實戰），附 6 張 GitHub 實際頁面截圖於 `content/assets/`，並更新 `content/index.md` 總目錄。
- **[PUBLISH]** 更新 `content/articles/devops-blog-setup-and-git-walkthrough.md`，補寫 GitHub Pages 正式上線（含 `deploy.yml` 跨平台權限修復 `58b4c58` 與 Run #4 綠燈截圖 `github-actions-green.png`、`github-pages-live-home.png`）及 Cua Driver `0.73.7` 專案範圍 MCP 安裝與唯讀驗證紀錄。
