---
title: "開始使用 Obsidian + LLM Wiki + Quartz 部落格"
description: "介紹本部落格如何結合本地 Obsidian 審查、LLM Wiki 標籤引用管理與 Quartz v4 GitHub Pages 自動部署"
date: 2026-12-14
updated: 2026-12-14
type: article
tags:
  - ai/llm-wiki
  - devops/github-pages
  - tools/obsidian
  - tools/quartz
  - notes/workflow
draft: false
aliases:
  - "開始使用部落格"
  - "部落格運作指南"
---

這篇文章記錄了本部落格的核心設計與日常運作流程。整個系統只有一個目標：**讓作者專心寫出好內容，把繁瑣的標籤整理、雙向引用與網頁編譯交給自動化工具處理。**

## 整體架構分工

1. **Obsidian（本地書房與審查台）**：直接開啟 `content/` 資料夾作為 Vault，提供流暢的 Markdown 編輯、雙向連結自動補全與關聯圖譜（Graph View）。
2. **[[llm-wiki|LLM Wiki 知識庫工作流]]（AI 知識管理員）**：依照 `WIKI_SCHEMA.md` 與 `AGENTS.md` 規範，協助將零散筆記整理成標準文章、套用受控標籤並建立概念頁互相引用。
3. **Quartz v4 + GitHub Pages（靜態網頁呈現層）**：當文章推上 GitHub `main` 分支時，GitHub Actions 會自動將 `content/` 中標記為 `draft: false` 的文章編譯成網頁並公開上線。

## 日常寫作四步驟

1. **隨手寫草稿**：在 Obsidian 的 `content/raw/` 資料夾（本機專用，不會進 Git）寫下想法、學習紀錄或貼上截圖。
2. **請 AI 收錄（Ingest）**：請 AI 依規則整理成英文小寫檔名放進 `content/articles/`，補齊 Frontmatter、標籤與出站引用，此時先保持 `draft: true`。
3. **在 Obsidian 重新審查**：打開文章與右側 Graph View 檢查邏輯與引用，並執行 `.\scripts\wiki-lint.ps1` 確認無斷鏈或違規。
4. **發佈上線（Publish & Push）**：確認無誤後改為 `draft: false`（並更新 [[index|首頁總目錄]]），執行 `git push` 即由 GitHub Actions 自動發佈。完整實戰案例可參考 [[devops-blog-setup-and-git-walkthrough|從零建置 DevOps 部落格框架與 Git 上傳實戰紀錄]]。

## 相關閱讀

- [[devops-blog-setup-and-git-walkthrough|從零建置 DevOps 部落格框架與 Git 上傳實戰紀錄]]
- [[llm-wiki|LLM Wiki 知識庫工作流]]
- [[index|首頁總目錄]]
