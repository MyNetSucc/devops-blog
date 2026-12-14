# 本機私密草稿與原始素材區（`content/raw/`）

這個資料夾專門用來放你**還沒整理、不打算直接公開**的靈感、課堂筆記、網頁摘錄與草稿。

## 安全保護機制
- `.gitignore` 已設定忽略 `content/raw/*`（只保留本份 `README.md`），你在這裡建立的筆記與 `content/raw/assets/` 截圖**永遠不會被上傳到 GitHub**。
- `quartz.config.ts` 的 `ignorePatterns` 也已排除 `raw`，Quartz **永遠不會把這裡打包成公開網頁**。
- 這裡的檔名**不限制英文**，你可以直接用繁體中文隨手記錄。

## 使用流程
1. 在 Obsidian 新增筆記（預設會自動落在這個資料夾）並專心寫內容。
2. 寫好後請 AI 執行 **Ingest（收錄整理）**，AI 會自動轉成英文小寫 kebab-case 檔名放到 `content/articles/`（標記 `draft: true`）、搬移引用到的截圖到 `content/assets/`、並補齊標籤與雙向 `[[引用]]`。
3. 在 Obsidian 審查完成後，改為 `draft: false`（或請 AI 執行 **Publish**）再推送上線。
