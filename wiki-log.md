# LLM Wiki 維護日誌（`wiki-log.md`）

本檔案採**僅追加（Append-Only）**方式，依時間順記錄每一次知識庫的初始化、收錄（`INGEST`）、發佈（`PUBLISH`）與健檢（`LINT`）。

---

## 2026-12-14

- **[INIT]** 初始化 DevOps 學習歷程部落格架構（Quartz v4 + Obsidian Vault 對齊 `content/` + GitHub Pages 自動部署）。
  - 建立規範文件：`WIKI_SCHEMA.md`、`AGENTS.md`、`wiki-log.md`
  - 建立起步內容：`content/index.md`、`content/articles/welcome-to-llm-wiki.md`、`content/wiki/llm-wiki.md`
- **[PUBLISH]** 發佈實作紀錄文章 `content/articles/devops-blog-setup-and-git-walkthrough.md`（涵蓋主題一框架建置與主題二 Git 上傳實戰），附 6 張 GitHub 實際頁面截圖於 `content/assets/`，並更新 `content/index.md` 總目錄。
- **[PUBLISH]** 更新 `content/articles/devops-blog-setup-and-git-walkthrough.md`，補寫 GitHub Pages 正式上線（含 `deploy.yml` 跨平台權限修復 `58b4c58` 與 Run #4 綠燈截圖 `github-actions-green.png`、`github-pages-live-home.png`）及 Cua Driver `0.73.7` 專案範圍 MCP 安裝與唯讀驗證紀錄。
- **[LINT]** 全站內容與部署優化：核對 `.github/workflows/deploy.yml`（含 `push`、`workflow_dispatch`、`concurrency` 與最小權限）；補齊 `devops-blog-setup-and-git-walkthrough.md` 全部 8 張截圖的繁體中文 `alt` 替代文字與摘要；於 `welcome-to-llm-wiki.md` 與 `llm-wiki.md` 補上雙向引用；更新 `content/index.md` 標籤與導覽連結及 `quartz.layout.ts` 頁尾 GitHub Repo 連結；通過 `wiki-lint.ps1` 零錯誤零警告檢查。

## 2026-12-16

- **[PUBLISH]** 補齊課程 4-1（`.github/workflows/deploy.yml` 加入 `test` 站檢查 `title`/`date` 並串接 `deploy: needs: test`）與 5-1（以 `update-about` 分支新增 `content/articles/about-me.md` 並更新 `content/index.md`，透過 GitHub PR 審查合併上線）。

- **[PUBLISH]** 發佈學習紀錄文章 `content/articles/hands-on-devops-course-1-1-to-6-2.md`（記錄 2026-12-16 於 `C:\study-blog`、`MyNetSucc/study-blog` 與 `MyNetSucc/team-blog-directory` 手打完成 1-1～6-2 全部 104 動作的歷程、排錯與觀念，不含任何敏感原文），同步更新 `content/index.md` 總目錄並通過 `wiki-lint.ps1` 檢查。
