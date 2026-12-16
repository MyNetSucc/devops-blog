---
title: "DevOps 手打實作全紀錄（1-1～6-2）：從 Git 版控、CI/CD 到小組 PR 與衝突解決"
description: "記錄 2026-12-16 親手在 C:\\study-blog 與 MyNetSucc/study-blog（及小組倉庫 team-blog-directory）完成 DevOps 課程 1-1 至 6-2（動作 01～104）的完整實作歷程、排錯心得與核心觀念。"
date: 2026-12-16
updated: 2026-12-16
type: article
tags:
  - devops/git
  - devops/ci-cd
  - devops/github-pages
  - tools/quartz
  - notes/workflow
draft: false
aliases:
  - "DevOps 手打實作全紀錄"
  - "1-1到6-2手打紀錄"
---

今天（2026-12-16）沿著課程指令講義，從零開始在獨立的本機資料夾 `C:\study-blog`（對應公開倉庫 [MyNetSucc/study-blog](https://github.com/MyNetSucc/study-blog)）與小組共用倉庫 [MyNetSucc/team-blog-directory](https://github.com/MyNetSucc/team-blog-directory)，親手打完 **1-1 到 6-2 全部 10 支影片、104 個動作**。

這篇文章整理整個手打過程的關鍵里程碑、踩到的真實錯誤與排錯方式，以及實際操作過後真正內化的 DevOps 核心觀念。

---

## 一、1-1 ～ 2-1：從本機版控、三層寫作分工到 GitHub 遠端同步（動作 01～35）

1. **環境檢查與 PowerShell 執行原則排錯（1-1）**
   - 確認 `git`、`node`、`npm` 時，遇到 Windows PowerShell 預設停用指令碼執行導致 `npm -v` 失敗；以 `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned` 放行目前使用者的本機腳本後順利排除。
   - 複製 Quartz 範本、清掉原作者的 `.git` 與 `.github`、初始化自己的 `main` 分支，建立 `content/`（公開文章）、`raw/`（不公開原文素材）、`wiki/`（不公開概念卡）三層架構，並把 `raw/` 與 `wiki/` 寫進 `.gitignore`，留下首筆根提交 `bb1bbd9`。
2. **一件事存一筆與 `git revert` 安全撤回（1-2）**
   - 依序完成「新增讀後筆記（`74a58d6`）→ `git diff` 比對後修正標籤（`de36fdb`）→ 故意提交錯誤（`487be9a`）→ `git revert HEAD` 反向抵銷（`4e02a46`）」。
   - **學到的觀念**：撤回錯誤時不抹除歷史，而是新增一筆反向紀錄，讓團隊事後仍能完整追溯脈絡。
3. **推送上 GitHub 與 `fetch`／`pull` 同步（2-1）**
   - 建立公開倉庫 `MyNetSucc/study-blog`、綁定 `origin` 並推送 `main`（確認 `raw/` 與 `wiki/` 皆未上傳）。
   - 在 GitHub 網頁編輯文章後，回到本機先 `git fetch` 確認雲端進度，再用 `git pull` 拉回同步（`298a678`）。

---

## 二、3-1 ～ 3-2：GitHub Actions 自動部署上線與建置失敗保護（動作 36～53）

- **3-1 自動部署上線**：
  - 建立 `.github/workflows/deploy.yml`，將分支設為 `main`，並依 Windows 跨平台實務改用 `node quartz/bootstrap-cli.mjs plugin install` 與 `node quartz/bootstrap-cli.mjs build` 避免 Linux 執行權限錯誤。
  - 在 GitHub `Settings → Pages` 切換 Source 為 `GitHub Actions` 後推送 `6506d99 加上自動部屬`，觸發 Actions Run `#49736768199`（**Success，41s**，`build` 25s → `deploy` 9s），線上部落格 [https://mynetsucc.github.io/study-blog/](https://mynetsucc.github.io/study-blog/) 順利上線。
- **3-2 故意寫壞文章驗證保護機制**：
  - 推送格式錯誤（標題缺結尾引號）的 `練習壞掉.md`（`8ab9bf9`），親眼看到 `build` 站亮紅叉（Run `#49739269280`）並**自動中止 `deploy`**，線上正式網站完全不受影響。
  - 透過 Actions Log 定位錯誤、補上引號重推恢復綠燈（`fa7a9f4`），最後以 `git rm` 乾淨移除練習檔（`8d219f1`）。

---

## 三、4-1：加入 `test` 品管關卡與 `deploy.yml` 縮排少 1 格實戰排錯（動作 54～60）

為了避免漏寫 `title:` 或 `date:` 的文章被推上線，在 `build` 與 `deploy` 之間插入 **`test` 測試站（Quality Gate）**，並將 `deploy` 改為 `needs: test`。

### 踩雷與排錯紀錄：YAML 縮排少 1 格導致 0 秒失敗
- **現象**：提交 `3813020 加上test站` 推送後，Actions Run `#49741357210` 在 **0 秒直接失敗**，顯示 `This run likely failed because of a workflow file issue.`。
- **根因**：逐行檢查 `.github/workflows/deploy.yml` 第 52～62 行，發現 `test:` 區塊混用了 1 格縮排，且第 58 行 `run: |` 前面只有 **5 個空白**，比第 57 行 `name:`（6 個空白）**少了 1 格未垂直對齊**，導致 YAML 語法解析直接報錯。
- **修正與驗證**：將 `test:` 區塊統一改為標準 2 格縮排（對齊 `name:` 與 `run:`）並提交 `0bccf97 修正 deploy.yml test 站縮排` 推送，Actions Run `#49743875422` 立即 **`build → test → deploy` 三站全綠（48s）**。
- **品質關卡實測**：接著故意推送缺標題的練習檔（`b625f7e`），Run `#49744045072` 在 `test` 站精準亮紅燈擋下部署；補上標題（`6891d72`）恢復三站全綠後，以 `git rm` 清理練習檔（`dc7d22c`）。

---

## 四、5-1：用 Branch 與 Pull Request 安全更新部落格（動作 61～71）

因為推送到 `main` 會直接觸發自動部署，未完成的修改不該直接寫在主線上：

1. 從 `main` 開出獨立分支 `update-about`，新增 `content/關於我.md` 並提交（`4bd526e`）。
2. 切回 `main` 驗證工作區沒有 `關於我.md`（確認分支隔離生效），再推送 `update-about` 至遠端。
3. 於 GitHub 建立 [PR #1（`新增:關於我`）](https://github.com/MyNetSucc/study-blog/pull/1)，檢視變更後合併進 `main`（`25f53c5`）並刪除遠端分支。
4. 合併後自動觸發 Actions Run `#49745458901`（**Success，45s**，`build → test → deploy` 三站全綠），線上部落格左側目錄立刻出現「關於我」；回到本機 `git pull`、`git branch -d` 與 `git fetch --prune` 完成收尾。

---

## 五、5-2：敏感檔案補救演練與「Git 歷史不會消失」鐵律（動作 72～77）

> 本節僅記錄演練檔名與處理結果，不含任何敏感內容原文。

- **演練流程**：切出獨立練習分支 `practice-mistake`，模擬誤推 `不該公開.md`（`23e7206`）至公開倉庫；接著執行 `git rm 不該公開.md` 並將 `不該公開.md` 加入 `.gitignore` 後提交推送（`d656051`），最後刪除本地與遠端 `practice-mistake` 分支。
- **驗證結果**：本機工作區、`git ls-files` 追蹤清單與遠端 `main` 根目錄皆已確認無 `不該公開.md`，Actions Run `#49748022047` 三站全綠、線上部落格運作正常。
- **最關鍵的資安觀念**：透過 `git show HEAD~1` 親自驗證——**即使刪檔、加入 `.gitignore`、甚至刪掉分支，曾經推上公開倉庫的舊 Commit 歷史依然查得到內容**。因此真實情境下若誤推金鑰或密碼，標準補救順序永遠是：
  1. **第一步：立刻到對應服務撤銷／更換金鑰或密碼**
  2. **第二步：`git rm` 移除追蹤**
  3. **第三步：將檔名或規則加入 `.gitignore`**

---

## 六、6-1 ～ 6-2：小組共用倉庫協作、PR 審查與手動解決合併衝突（動作 78～104）

從單人部落格進階到團隊協作，於小組共用倉庫 [MyNetSucc/team-blog-directory](https://github.com/MyNetSucc/team-blog-directory)（本機 `C:\team-blog-directory`）完整演練：

1. **各自開分支、不直接改 `main`（6-1）**：
   - Clone 共用倉庫後開分支 `add-Eric`，在 `名錄.md` 新增自己的資料並提交 `61a3381 加入名錄:Eric`，推送發起 [PR #1](https://github.com/MyNetSucc/team-blog-directory/pull/1)。
2. **依 Review 意見在同分支補推更新 PR（6-2 前段）**：
   - 收到 Review 評論後，不需關閉重開 PR，直接在原本的 `add-Eric` 分支提交 `87bab32 主題寫具體` 並 `git push`，PR #1 自動更新後完成合併（`094153e`）。
3. **遭遇合併衝突（Merge Conflict）與手動保留兩行（6-2 後段）**：
   - 演練兩人改到同一檔案相同位置引發的合併衝突，拉取最新主線合併進分支後，手動整理衝突標記（移除 `<<<<<<<`、`=======`、`>>>>>>>`），**完整保留「Eric」與「組員A」兩行資料**並提交 `8fada97 解決衝突:兩行都留`。
   - 透過 [PR #2](https://github.com/MyNetSucc/team-blog-directory/pull/2) 合併至 `main`（`80c5d73`），回到本機 `git pull` 同步並清理本地與遠端 `add-Eric` 分支，最終 `名錄.md` 完整保留兩位組員資料。

---

## 總結：一整套 DevOps 最小可行工作流

走完這 10 支影片、104 個動作後，把零散指令串成了一條清楚的自動化與協作鏈：

- **本地開發**：三層資料夾分工（`content / raw / wiki`）＋ `.gitignore` 防洩漏 ＋ 小步提交。
- **自動化品管與部署**：`git push` → `build`（建置）→ `test`（格式品質關卡）→ `deploy`（自動上架 GitHub Pages）。
- **安全協作**：改動一律走 `branch` + `PR` 審查，遇到合併衝突冷靜保留雙方內容，遇到敏感檔外洩第一時間作廢金鑰。

---

## 相關閱讀

- [[devops-blog-setup-and-git-walkthrough|從零建置 DevOps 部落格框架與 Git 上傳實戰紀錄]]
- [[about-me|關於我：雲端與 DevOps 學習筆記]]
- [[llm-wiki|LLM Wiki 知識庫工作流]]
- [[welcome-to-llm-wiki|開始使用 Obsidian + LLM Wiki + Quartz 部落格]]
