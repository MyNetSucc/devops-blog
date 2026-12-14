# LLM Wiki 知識庫規範（`WIKI_SCHEMA.md`）

本文件定義本部落格與知識庫的統一格式、命名規則、受控標籤體系與雙向引用規範。所有 AI 代理人（Antigravity、Claude Code、Gemini CLI 等）在維護 `content/` 時必須嚴格遵守。

---

## 1. 目錄邊界與隱私規則

| 目錄 | 用途 | 是否進 Git | 是否由 Quartz 發佈 |
|------|------|------------|--------------------|
| `content/raw/` | 作者本機靈感、未整理草稿、截圖（`raw/assets/`） | 否（僅保留 `README.md`） | 否（`ignorePatterns` 排除） |
| `content/templates/` | Obsidian 筆記範本 | 是 | 否（`ignorePatterns` 排除） |
| `content/.obsidian/` | Obsidian Vault 共用設定（排除 `workspace*.json`） | 部分是 | 否（`ignorePatterns` 排除） |
| `content/index.md` | 部落格首頁 + LLM Wiki 總目錄（MOC） | 是 | 是 |
| `content/articles/` | 部落格正式文章（長文、學習歷程、實作筆記） | 是 | 是（僅 `draft: false`） |
| `content/wiki/` | 常青概念頁與工具知識點（供文章互相引用） | 是 | 是（僅 `draft: false`） |
| `content/assets/` | 公開文章嵌入的圖片與附件 | 是 | 是 |

---

## 2. 檔案命名與網址慣例（Canonical Slug）

- `content/articles/` 與 `content/wiki/` 內的 Markdown 檔名一律採用 **英文小寫 kebab-case**：
  - 正規表達式：`^[a-z0-9]+(-[a-z0-9]+)*\.md$`
  - 正確範例：`welcome-to-llm-wiki.md`、`llm-wiki.md`、`github-pages-ci-cd.md`
  - 錯誤範例：`Welcome.md`、`LLM_Wiki.md`、`學習筆記.md`
- 繁體中文顯示名稱寫在 Frontmatter 的 `title` 與 `aliases` 中。
- `content/raw/` 內草稿不限檔名（可用中文隨手寫），由 AI 在 `Ingest` 階段轉換為英文小寫 kebab-case。
- `content/articles/` 與 `content/wiki/` 不可有同名 Markdown 檔案（避免最短路徑 `[[slug]]` 產生歧義）。

---

## 3. YAML Frontmatter 標準格式

每篇位於 `content/articles/` 與 `content/wiki/` 的檔案必須包含以下欄位：

```yaml
---
title: "繁體中文文章標題"
description: "一到兩句摘要，供網站預覽卡片與搜尋結果顯示"
date: 2026-12-14
updated: 2026-12-14
type: article          # article | concept | moc
tags:
  - ai/llm-wiki
  - tools/obsidian
draft: true            # 審查完成改為 false 才發佈到公開網站
aliases:
  - "中文簡稱或別名"
---
```

- **必填欄位**：`title`、`date`、`type`、`tags`（`index.md` 至少須含 `title`、`type: moc`、`draft: false`）。
- **`draft` 預設值**：新收錄的文章一律先設為 `draft: true`，等作者在 Obsidian 審查完畢才改為 `draft: false`。

---

## 4. 受控標籤體系（Tag Taxonomy）

為避免標籤無限膨脹，所有標籤必須：
1. 全小寫英數與連字號（kebab-case），最多兩層分類（`主分類/子主題`）。
2. 每篇文章建議 **2–5 個標籤**。
3. AI 收錄時**優先沿用下方已核准標籤**；若確實需要新增分類，必須同步補入本清單。

### 已核准標籤清單
- `ai/llm-wiki` — LLM Wiki 知識管理模式與 AI 協作維護
- `devops/ci-cd` — 自動化建置、測試與部署流程（GitHub Actions 等）
- `devops/github-pages` — GitHub Pages 靜態網站託管與設定
- `devops/git` — Git 版本控制與分支工作流
- `tools/obsidian` — Obsidian 編輯器、圖譜、雙向連結與外掛技巧
- `tools/quartz` — Quartz v4 靜態網站框架設定與客製化
- `notes/workflow` — 個人寫作、審查與學習歷程方法論

---

## 5. 雙向連結與引用規則（Native Obsidian + Quartz 相容）

1. **強制使用最短路徑 Wikilink**：`[[slug]]` 或 `[[slug|中文顯示文字]]`。
   - 範例：`[[llm-wiki|LLM Wiki 知識庫工作流]]`、`[[welcome-to-llm-wiki#日常寫作四步驟|日常寫作四步驟]]`。
2. **嚴禁裸別名（Bare Alias）**：
   - 不可寫 `[[LLM Wiki 知識庫工作流]]`（原生 Obsidian 無法解析裸別名，點擊會誤建新空檔）。
   - `aliases` 僅供 Obsidian 自動補全時自動展開為 `[[llm-wiki|LLM Wiki 知識庫工作流]]`。
3. **概念頁抽取原則**：
   - 當某個核心概念在 2 篇以上文章被反覆提及，或作者明確要求整理為知識點時，於 `content/wiki/` 建立獨立 `type: concept` 頁面，並在相關文章建立引用。
4. **禁止跨界與指向草稿的公開連結**：
   - 已發佈頁面（`draft: false`）**絕對不可**連結到 `raw/`、`raw/assets/` 或任何 `draft: true` 頁面（Quartz 的 `RemoveDrafts` 會移除草稿，導致公開網站出現死鏈）。
   - 公開文章使用的圖片必須放在 `content/assets/`（或 `content/articles/assets/`、`content/wiki/assets/`）。
