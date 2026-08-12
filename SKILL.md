---
name: wayground_quiz_creator
description: 當使用者要求「到 WayGround 出題」、「建立 WayGround 遊戲」、「自動化出 Quizizz 題目」、「做 WayGround 猜燈謎/問答」或提及關鍵字「WayGround」或「Quizizz」時觸發。此 Skill 指引 AI 使用本地 Chrome Profile 配合 WayGround CLI 腳本 (wayground.py) 自動填寫題幹、搜尋配圖並儲存發布。
---

# WayGround CLI 自動化出題與互動遊戲建置指南 (WayGround Quiz Creator Skill)

本 Skill 用於指引 AI 讀取使用者的題目內容（或自行生成題目），並呼叫本機自動化出題腳本 `wayground.py` 登入使用者的帳號，自動將題目送上 WayGround (Quizizz) 平台並發布。

## 目前實作狀態

目前已實測：登入 Session、從 WayGround 建立新的評估、建立選擇題、填寫題幹與選項、標記正確答案並儲存題目、建立填空題並填入正確答案、複選題（MSQ）同時標記多個正確選項並儲存、投票題，以及開放式回答。標題保存、題序穩定化與發布流程仍須逐一實測；未經實測不得回報發布成功。

## 🛠️ CLI 運作環境與指令定位

* **CLI 腳本路徑**：專案根目錄下的 `wayground.py`
* **Python 解釋器**：`python`（或直接使用本機 Python 3.10+）
* **CDP 真實登入瀏覽器啟動指令**（用於登入過期時）：
  ```powershell
  python wayground.py chrome-login
  ```
* **自動出題主指令**：
  ```powershell
  python wayground.py create --content [JSON檔案路徑] [--publish]
  ```
  * `--publish`：建立完畢直接發布，若不加則預設儲存為草稿 (Draft)。
  * `--no-headless`：顯示瀏覽器即時畫面。
  * `--cdp-url http://127.0.0.1:9335`：直接使用已登入的專用 Chrome；若 `state.json` 未包含完整登入狀態，優先使用此模式。

---

## 📋 題目 JSON 配置格式與題型規範

當使用者提供大綱或要求出題時，AI 應先在 `output/` 資料夾下產生符合以下結構的 JSON 實體檔案，再呼叫 CLI 執行出題：

```json
{
  "title": "互動遊戲標題",
  "description": "活動的簡短說明",
  "questions": [
    {
      "question": "題目題幹描述 (例如：猜燈謎...打一日常用品)",
      "answers": ["選項A", "選項B", "選項C", "選項D"],
      "correct": 0,
      "type": "quiz",
      "time_limit": 30,
      "image_search": "圖片搜尋關鍵字 (如: apple)"
    }
  ]
}
```

### 支援題型規範 (`type` 欄位)
1. **多選測驗題 (`"type": "quiz"` 或 `"multiple_choice"`)**：
   * `answers`：必須提供 2 至 4 個選項。
   * `correct`：正確答案的索引值（0-3）。
2. **簡答/填空題 (`"type": "fill_in_the_blank"` 或 `"type_answer"`)**：
   * `answers`：提供 1 個或多個可接受的正確謎底。
   * `correct`：通常填 `0`。
3. **複選題 (`"type": "checkbox"`)**：
   * `answers`：提供 2 至 4 個選項。
   * `correct`：正確答案索引陣列，例如 `[0, 2]`。
4. **投票活動 (`"type": "poll"`)**：
   * `answers`：提供最多 4 個投票選項。無須 `correct` 勾選。
5. **開放式回答 (`"type": "open_ended"`)**：
   * `answers`：填寫空陣列 `[]`（玩家自由作答）。

---

## 🚀 AI 出題自動化流程執行步驟

### 步驟 1：產出題目 JSON 實體檔
* 將題目整理成上述 JSON 格式，並一律直接寫入並建立實體檔案，存放在工作區的 `output` 資料夾中（例如 `output/wayground_riddles.json`）。
* **重要**：絕對不可只在對話框輸出程式碼區塊讓使用者自行複製。

### 步驟 2：執行 Session 效能檢查
* 執行 `python wayground.py check` 確保本機 Session 依然有效。
* 若顯示 `[失效] 登入憑證可能已過期`：
  - 提示使用者執行 `python wayground.py chrome-login` 重啟瀏覽器，並手動完成登入後，在對話框回覆「我登入好了」，再由 AI 執行 `python wayground.py grab-session` 儲存憑證。

### 步驟 3：呼叫 CLI 執行出題
* 執行 create 指令，建立網頁與填寫題目：
  ```powershell
  python wayground.py create --content output/wayground_riddles.json --publish
  ```
* 程式會自動以 Playwright 完成標題與題目填寫，後置自動儲存草稿或發布。
