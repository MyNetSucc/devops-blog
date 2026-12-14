---
title: "LLM Wiki 知識庫工作流"
description: "以 LLM 作為知識編譯器，持續將原始筆記整理為互相引用的 Markdown Wiki 知識圖譜"
date: 2026-12-14
updated: 2026-12-14
type: concept
tags:
  - ai/llm-wiki
  - tools/obsidian
  - notes/workflow
draft: false
aliases:
  - "LLM Wiki"
  - "知識庫工作流"
---

## 定義

**LLM Wiki** 是一種將大型語言模型當成「知識編譯器」的個人知識管理模式：作者專注產出原始素材與想法，由 LLM 依照固定規範（Schema）持續將新內容整合進一份**長期累積、高度互連的 Markdown 知識庫**，而不是每次提問才從頭搜尋零散文件。

## 四大核心操作

1. **Ingest（收錄整理）**：將 `raw/` 中的原始筆記轉為標準文章（預設 `draft: true`），補齊 Frontmatter、受控標籤與出站 `[[wikilinks]]`，但不更動已發佈頁面。
2. **Publish（正式發佈）**：待作者於 Obsidian 審查後，切換為 `draft: false`、更新 [[index|首頁總目錄]] 並視需要補齊相關頁面的雙向引用。
3. **Query（查詢綜合）**：根據現有 Wiki 目錄與文章回答問題、串聯跨主題觀點。
4. **Lint（健康檢查）**：結合本地腳本 `scripts/wiki-lint.ps1` 與語意審查，定期清除斷鏈、孤兒頁與重複標籤。

## 為什麼適合搭配 Obsidian 與 Quartz？

- **Obsidian** 就像知識庫的 IDE，原生支援純文字 Markdown、雙向連結與關聯圖譜，非常適合人類進行發佈前審查。
- **Quartz v4** 原生讀懂 Obsidian 的 `[[slug|顯示文字]]` 語法與標籤結構，能把本地知識庫無縫變成可公開閱讀的數位花園。

## 相關文章與概念

- [[welcome-to-llm-wiki|開始使用 Obsidian + LLM Wiki + Quartz 部落格]]
- [[devops-blog-setup-and-git-walkthrough|從零建置 DevOps 部落格框架與 Git 上傳實戰紀錄]]
- [[index|首頁總目錄]]
