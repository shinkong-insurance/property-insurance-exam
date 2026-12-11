# 產險站後台：啟用與維運

> **狀態：2026-12-11 已啟用。** Supabase 專案 `ShinKong Property Exam`（`rjfrgxusrircclwjoojb`，東京 ap-northeast-1），組織「Property Insurance Exam」（FREE），管理員 `admin@shinkong.edu.tw`。
> 正式站：https://shinkong-insurance.github.io/property-insurance-exam/ ・後台：https://shinkong-insurance.github.io/property-insurance-exam/admin.html
> 上線前先部署 `/preview/` 用假學員 ZZTEST01 實測，上線後再用 ZZTEST02 實測正式站；兩筆測試資料請在後台刪除。

比照 INV 投資型站：Supabase **免費方案**、獨立組織（不在 Vinnha 組織，不計費）。
Claude 的 Supabase 工具連不到這個專案，資料庫變更一律「Claude 準備 SQL → Eric 貼到 SQL Editor 執行」。

## 架構

| 部分 | 檔案 | 說明 |
|---|---|---|
| 學員端登入＋紀錄上傳 | `index.html` 開頭的 `PROP_BACKEND`、`PropSync` | 單位＋員編＋姓名登入（三欄相同＝同一人）；每題作答、模擬考成績、每日開站次數上傳 |
| 後台 | `admin.html` | 使用統計（每日趨勢、類別、單位、模擬考）、學員列表（搜尋／篩選／匯出 CSV／停用／刪除／備註）、易錯題 |
| 資料庫 | `supabase/migrations/20261211_prop_backend.sql` | 5 張表＋函數＋權限，可重複執行；最下方有回滾 |
| 防暫停 | `.github/workflows/supabase-keepalive.yml` | 每天呼叫 `rpc/keepalive`；每月 1 號提交時間戳記 |

**`PROP_BACKEND.url` 留空 = 後台停用**：網站維持原本「免登入、只存本機」，不會連任何伺服器。

### 學員端權限
- 學員端（anon key）不能直接讀寫任何資料表，只能呼叫 `prop_login`、`prop_ping`、`prop_log`、`keepalive`。
- 登入後拿到的 token 只能新增「自己」的紀錄；看不到別人的資料。
- 後台以 `is_exam_admin()` 判斷管理員 Email（預設 `admin@shinkong.edu.tw`，要加人就改這個函數）。
- Supabase Advisors 對 `prop_login`／`prop_ping`／`prop_log` 顯示「anon 可執行 SECURITY DEFINER 函數」是刻意的（學員必須能登入與上傳），不用處理。

### 考生端不會因為後台出問題而不能練習
- 伺服器連不上（含免費方案被暫停）時：登入照樣進站，作答先存在手機佇列，恢復後自動補登入、補上傳（重送不會重複計算）。
- 錯題本、收藏、學習進度仍存在手機本機，與登入無關。
- 只有「後台把學員停用」時，學員下次開站會被擋在登入頁。

## 第一次啟用（Eric 操作，約 15 分鐘）

1. **建立專案**：Supabase Dashboard → 新組織「Property Insurance Exam」（Free）→ New project
   - 名稱 `ShinKong Property Exam`，區域選 Tokyo 或 Seoul，資料庫密碼存到密碼管理器。
   - 免費方案每個帳號最多 2 個免費專案：INV 用掉 1 個，這是第 2 個。
2. **建表**：SQL Editor → 貼上 `supabase/migrations/20261211_prop_backend.sql` 全文 → Run。
3. **建立管理員**：Authentication → Users → Add user → `admin@shinkong.edu.tw`＋密碼（勾 Auto Confirm）。
4. **把網址與金鑰交給 Claude**：Project Settings → API Keys，複製 Project URL 與 **Publishable key**（`sb_publishable_…`，公開金鑰）。**不要給 Secret key。**
5. Claude 會：填入 `index.html`／`admin.html` 的 `PROP_BACKEND` → 先部署到 `/preview/` 用假資料實測 → 上線正式站 → 實測正式站。keep-alive workflow 已內建網址與公開金鑰預設值，不需另設 repo variables。

## 回滾

- 只要把 `index.html` 的 `PROP_BACKEND.url` 改回 `""` 並 push，網站立即回到免登入模式（本機紀錄不受影響）。
- 資料庫整個移除：migration 檔最下方的回滾 SQL。

## 備份

免費方案沒有自動備份：每月用 `exam-ops/scripts/backup_exam_data.py` 匯出到 Google Drive（需新增 `--site prop` 設定，啟用後由 Claude 補上）。
