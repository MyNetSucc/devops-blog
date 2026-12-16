---
title: "關於我：雲端與 DevOps 學習筆記"
description: "介紹我的雲端與 DevOps 學習方向、證照準備進度，以及透過 Branch 與 PR 安全更新部落格的實作紀錄"
date: 2026-12-16
updated: 2026-12-16
type: article
tags:
  - devops/git
  - devops/ci-cd
  - notes/workflow
draft: false
aliases:
  - "關於我"
---

## 我是誰、在學什麼

我在學雲端與 DevOps，這裡是我的個人學習歷程部落格，記錄每一個動手實作的步驟、排錯經驗與觀念整理。

- **目前準備方向**：AWS SAA（Solutions Architect Associate）、Git／GitHub 版本控制、CI/CD 自動化部署與資訊安全基礎。
- **部落格運作方式**：透過 Obsidian 本地撰寫與審查、LLM Wiki 維護雙向連結，再經由 GitHub Actions 的 `build → test → deploy` 三站自動發布到 GitHub Pages。

## 這篇文章怎麼上線的（5-1 Branch & PR 實作）

這篇「關於我」是依照課程 **5-1** 的標準協作流程建立的：

1. 從 `main` 開出獨立分支 `update-about`，確保草稿修改不影響線上正式網站。
2. 在分支上新增文章、更新首頁目錄，並通過 `wiki-lint.ps1` 與 CI `test` 站（檢查 `title` 與 `date`）驗證。
3. 推送分支到 GitHub 並發起 **Pull Request（PR）**，審查 `Files changed` 確認無誤後合併回 `main`、自動部署上線，再同步本機並清理用完的分支。

## 相關閱讀

- [[welcome-to-llm-wiki|開始使用 Obsidian + LLM Wiki + Quartz 部落格]]
- [[devops-blog-setup-and-git-walkthrough|從零建置 DevOps 部落格框架與 Git 上傳實戰紀錄]]
- [[llm-wiki|LLM Wiki 知識庫工作流]]
