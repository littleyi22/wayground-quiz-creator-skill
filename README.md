# wayground-cli 🎮

> 👨‍🏫 由 **[奕鈞老師](https://ijun-ai.com/)** 製作 | [ijun-ai.com](https://ijun-ai.com/)

> 用 Python + Playwright 驅動真實 Chrome，讓 AI Agent 或腳本自動在 WayGround (前身為 Quizizz) 建立互動遊戲與進行自動化出題。

> **目前進度：已實測登入、建立評估、選擇題、填空題、複選題、投票題與開放式回答的填寫及儲存；標題保存與題序穩定化仍在逐步修正，發布流程尚未宣稱完成。**

---

## ✨ 特色

- 🤖 **AI Agent 友善**：附帶標準 Skill 說明 (`SKILL.md`)，可直接讓 AI Agent 呼叫此 CLI 完成 WayGround 出題。
- 🖼️ **自動配圖與檢索**：支援關鍵字配圖檢索與自動插入圖片，打造豐富生動的題目。
- 💎 **多種題型逐步支援**：目前已實測單選測驗 (Multiple Choice)、簡答/填空 (Fill-in-the-blank)、複選題 (Checkbox)、投票 (Poll) 與開放式回答 (Open-ended)。
- 🔒 **零密碼外洩**：登入完全在您本機的真實 Chrome 中進行，session 僅存在本機 `~/.wayground/`，絕不上傳。
- 🏃 **背景靜默執行**：預設 Headless 背景出題，不干擾您的工作視窗。

---

## 📦 安裝 (Windows PowerShell)

```powershell
# 1. 下載並切換至專案資料夾
git clone https://github.com/littleyi22/wayground-quiz-creator-skill.git
cd wayground-quiz-creator-skill

# 2. 一鍵安裝依賴
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup.ps1
```

---

## 🔑 第一次登入與憑證獲取

```powershell
# 1. 開啟專用 Chrome 視窗，手動登入您的 WayGround / Quizizz 帳號 (Port: 9335)
python wayground.py chrome-login

# 2. 登入成功後，回到 PowerShell 擷取並儲存 Session 憑證
python wayground.py grab-session

# 3. 驗證登入狀態
python wayground.py check
# 看到 [OK] 登入有效 即表示設定完成！
```

---

## 🚀 快速出題

```powershell
# 使用範例 JSON 建立一個測驗（儲存為草稿 Draft）
python wayground.py create --content examples/quiz_example.json

# 建立完畢直接發布 (Publish)
python wayground.py create --content examples/quiz_example.json --publish

# 有頭模式（可即時看見瀏覽器自動操作過程）
python wayground.py create --content examples/quiz_example.json --no-headless

# 若登入狀態只存在已開啟的專用 Chrome，直接使用 CDP Session（推薦）
python wayground.py create --content examples/quiz_example.json --cdp-url http://127.0.0.1:9335

# 僅測試校驗 JSON 格式是否正確
python wayground.py create --content examples/quiz_example.json --dry-run
```

---

## 📋 指令速查

| 指令 | 說明 |
|---|---|
| `python wayground.py doctor` | 診斷本機環境（Python / Playwright / Chrome / 登入狀態）|
| `python wayground.py chrome-login` | 開啟專用 Chrome Profile (Port: 9335) 供手動登入 |
| `python wayground.py grab-session` | 從偵錯 Chrome 擷取 Session 並寫入 `~/.wayground/state.json` |
| `python wayground.py check` | 驗證本地 Session 是否仍有效 |
| `python wayground.py create --content x.json` | 讀取 JSON 並自動建立遊戲（預設 Headless + 存為草稿）|
| `python wayground.py create ... --publish` | 建立後直接發布 |
| `python wayground.py create ... --no-headless` | 有頭模式，可看見操作畫面 |
| `python wayground.py create ... --cdp-url http://127.0.0.1:9335` | 使用已登入的專用 Chrome Session 建立草稿（推薦） |
| `python wayground.py create ... --dry-run` | 只驗證 JSON 格式，不啟動瀏覽器 |

---

## 📝 題目 JSON 格式說明

所有題目均以一個 JSON 檔案定義，範例於 `examples/` 資料夾中：

```json
{
  "title": "互動測驗標題",
  "description": "活動的簡短說明（選填）",
  "questions": [
    {
      "question": "題幹描述（問題的完整文字）",
      "answers": ["選項 A", "選項 B", "選項 C", "選項 D"],
      "correct": 0,
      "type": "quiz",
      "time_limit": 30,
      "image_search": "圖片搜尋關鍵字 (英文效果較佳)"
    }
  ]
}
```

### 支援題型一覽

| `type` 值 | 題型名稱 | `answers` 規則 | `correct` 規則 |
|---|---|---|---|
| `quiz` / `multiple_choice` | 多選單選題 | 2–4 個選項 | 正確選項索引 (0-3) |
| `fill_in_the_blank` / `type_answer` | 簡答 / 填空題 | 1 個以上的接受解答 | 通常為 `0` |
| `checkbox` | 複選題 | 2–4 個選項 | 正確選項索引陣列 (如 `[0, 2]`) |
| `poll` | 投票活動 | 2–4 個投票選項 | 不需要 |
| `open_ended` | 開放式問答 | `[]` 空陣列 | 不需要 |

---

## 📂 範例檔案

| 檔案 | 說明 |
|---|---|
| [`examples/quiz_example.json`](examples/quiz_example.json) | 標準多選測驗題範例（台灣地理） |
| [`examples/riddles_example.json`](examples/riddles_example.json) | 猜燈謎簡答/填空題範例 |
| [`examples/premium_example.json`](examples/premium_example.json) | 複選題 + 投票 + 開放式問答綜合格式範例 |
| [`examples/checkbox_example.json`](examples/checkbox_example.json) | 已實測的複選題範例（多個正確選項） |
| [`examples/poll_example.json`](examples/poll_example.json) | 已實測的投票題範例 |
| [`examples/open_ended_example.json`](examples/open_ended_example.json) | 已實測的開放式回答範例 |

---

## 🤖 AI Agent 對接指南

本專案附帶 [`SKILL.md`](SKILL.md)，可直接作為 Antigravity / Claude / GPT 等 AI Agent 的 Skill 設定。

### Skill 觸發關鍵字（示例）
- 「到 WayGround 出題」
- 「幫我建立 WayGround / Quizizz 測驗」
- 「自動化出 WayGround 題目」
- 「做 WayGround 猜燈謎/問答」

### Agent 出題 SOP

```
1. 生成符合 JSON 格式的題目並寫入 output/ 資料夾
2. 執行 python wayground.py check 確認 Session 有效
3. 執行 python wayground.py create --content output/xxx.json [--publish]
4. 等待程式完成，回報發布結果
```

---

## 🔒 安全聲明

- 本工具**絕對不會、也無法看到**您的帳號密碼。
- 登入完全在您本機的真實 Chrome 瀏覽器中進行。
- Session 憑證僅存於本機 `~/.wayground/state.json`，請勿分享或提交此檔案。

---

## 📄 授權

MIT License - 奕鈞老師 (https://ijun-ai.com/)
