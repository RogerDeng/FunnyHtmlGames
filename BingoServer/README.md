# 🎱 5×5 多人即時賓果遊戲（GitHub Pages + Supabase 版）

本目錄是專為 **GitHub Pages** 靜態部署改寫的版本，透過 **Supabase Postgres + Realtime** 同步主持人與所有玩家的即時狀態，支援多房間並發遊玩。

## 檔案說明

- `index.html`：單頁式賓果遊戲（整合主持人控制台與玩家頁面，直接透過 Supabase 同步）
- `supabase_setup.sql`：建立 `bingo_rooms`、`bingo_players` 資料表、RLS 權限與 Realtime 推播的 SQL 腳本

---

## 部署與設定步驟

### 步驟 1：建立 Supabase 專案
1. 前往 [https://supabase.com](https://supabase.com) 登入或註冊免費帳號。
2. 點選 **New Project**，填入專案名稱與資料庫密碼，Region 選擇離你較近的地區（例如 **Tokyo** 或 **Singapore**），點 **Create new project** 等待初始化完成。

### 步驟 2：建立資料表與啟用 Realtime
1. 進入專案後，從左側選單點選 **SQL Editor** → **New query**。
2. 將本目錄中 `supabase_setup.sql` 的全部內容複製貼上。
3. 點擊右下角 **Run**，確認顯示 `Success`。

### 步驟 3：取得 API 連線資訊並填入 `index.html`
1. 在 Supabase 左側選單進入 **Project Settings（齒輪圖示）→ API**（或首頁的 **Connect**）。
2. 複製以下兩個值：
   - **Project URL**（格式如 `https://xxxxxxxxxxxx.supabase.co`）
   - **anon public / publishable key**（以 `eyJ...` 或 `sb_publishable_...` 開頭的公開金鑰；**切勿**使用 `service_role` / `secret` key）
3. 打開 `BingoServer/index.html`，修改第 192–193 行：
   ```js
   const SUPABASE_URL = 'https://你的專案ID.supabase.co';
   const SUPABASE_ANON_KEY = '你的_anon_或_publishable_key';
   ```

### 步驟 4：推送到 GitHub 並開啟 GitHub Pages
1. 將變更 commit 並 push 到你的 GitHub Repository：
   ```bash
   git add BingoServer
   git commit -m "Add Supabase-backed Bingo game for GitHub Pages"
   git push
   ```
2. 打開 GitHub Repository 頁面，點選上方 **Settings → Pages**。
3. 在 **Build and deployment → Source** 選擇 **Deploy from a branch**。
4. Branch 選擇 `main`（或你的預設分支）、資料夾選擇 `/ (root)`，按下 **Save**。
5. 等待 1–2 分鐘後，即可透過以下網址直接開始遊戲：
   ```
   https://<你的GitHub帳號>.github.io/<你的Repo名稱>/BingoServer/
   ```

---

## 遊玩方式

1. **主持人**：直接打開上方網址，系統會自動產生一組 6 碼房間代碼並顯示 QR Code（重新整理頁面不會遺失房間）。
2. **玩家**：用手機掃描 QR Code（或點選主持人複製的連結），輸入名字即可加入並取得 5×5 賓果盤。
3. **開始與抽號**：主持人設定「賓果獎人數」後按「▶ 遊戲開始」，接著逐次按「🎲 抽一個號碼」，所有玩家畫面會即時自動圈選並判定賓果。
