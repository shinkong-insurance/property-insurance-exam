# 產險考照練功房 property-insurance-exam

財產保險業務員資格測驗練習網頁（純前端、離線可用；可選用後台統計）。

- 線上使用：https://shinkong-insurance.github.io/property-insurance-exam/
- 內容：財產保險業務員考試題庫 1,635 題（已依公會 115.6 v3 勘誤表刪除 1 題），題題附答案解析，分八大類（財產保險法規與理論、火災、汽車、責任、傷害、健康、工程、運輸保險）
- 功能：分類練習、全真模擬考（產險實務 100 題/80 分 + 產險法規 50 題/50 分）、錯題本、收藏、學習進度
- 錯題本、收藏、學習進度保存在使用者瀏覽器本機（localStorage）
- 後台（選用，比照投資型站）：啟用後學員以「單位＋員編＋姓名」登入，作答與模擬考紀錄上傳到 Supabase，`admin.html` 看使用次數與練習統計。啟用步驟見 [`docs/BACKEND_SETUP.md`](docs/BACKEND_SETUP.md)；`index.html` 的 `PROP_BACKEND.url` 留空＝停用。2026-12-11 起已啟用（Supabase 專案 rjfrgxusrircclwjoojb，東京，免費方案）

## 更新網站內容

直接編輯 `index.html` 後 commit + push 到 `main` 分支即可，GitHub Pages 會自動重新部署。
