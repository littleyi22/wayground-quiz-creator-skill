# WayGround CLI 一鍵安裝與環境初始化腳本 (PowerShell)
# 👨‍🏫 由 奕鈞老師 製作 | https://ijun-ai.com/

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " 🚀 WayGround CLI (WayGround/Quizizz) 環境初始化" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. 檢查 Python
try {
    $pythonVer = python --version 2>&1
    Write-Host "[OK] 偵測到 Python: $pythonVer" -ForegroundColor Green
} catch {
    Write-Host "[錯誤] 未偵測到 Python！請先安裝 Python 3.10+ 並加入 PATH。" -ForegroundColor Red
    exit 1
}

# 2. 安裝 Python 套件依賴
Write-Host "`n[1/2] 正在安裝套件依賴 (requirements.txt)..." -ForegroundColor Yellow
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

# 3. 安裝 Playwright Chromium 核心
Write-Host "`n[2/2] 正在下載 Playwright Chromium 瀏覽器核心..." -ForegroundColor Yellow
python -m playwright install chromium

Write-Host "`n========================================" -ForegroundColor Green
Write-Host " 🎉 環境安裝完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "請依序執行以下指令進行第一次登入與驗證：" -ForegroundColor White
Write-Host "  1. python wayground.py chrome-login  (手動登入 WayGround/Quizizz 帳號)" -ForegroundColor Gray
Write-Host "  2. python wayground.py grab-session  (儲存登入憑證)" -ForegroundColor Gray
Write-Host "  3. python wayground.py check         (驗證憑證狀態)" -ForegroundColor Gray
Write-Host "  4. python wayground.py create --content examples/quiz_example.json  (測試出題)" -ForegroundColor Gray
