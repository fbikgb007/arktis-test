# ArktisTest — 鑑權驗證最小 App

目的：驗證杰理官方 iOS SDK 能否以預設 key 連上 Arktis Pro（Arktis Pro_S），
並用 cmdSetANC 切換通透/降噪。程式碼不含任何個人資料或憑證。

## 建置（GitHub Actions，免費）
1. 在 GitHub 建一個 repo（公開：標準 macOS runner 免費；私人：每月 US$12 額度內免費，
   帳號無付款方式時超額只停用不收費，有卡請先設 US$0 budget 並開啟達上限停用）。
2. 把本資料夾內容推上 main 分支，Actions 會自動建置未簽名 IPA，
   或到 Actions 頁手動 Run workflow。
3. 建置完成後下載 artifact `ArktisTest-unsigned-ipa`（retention 1 天，過期重跑即可）。

## 安裝（免費 Apple ID 側載）
1. iPhone 開啟 Developer Mode（設定 → 隱私權與安全性 → 開發者模式）。
2. 用 SideStore 或 AltStore Classic 以免費 Apple ID 簽名安裝 IPA
   （7 天到期需刷新；最多 3 個側載 App，含 SideStore 本身）。
3. 信任憑證：設定 → 一般 → VPN 與裝置管理 → 你的 Apple ID → 信任。

## 測試步驟
1. 完全關閉《原聲》App，耳機戴上（或開倉），手機藍牙開啟。
2. 開 ArktisTest → 按「掃描耳機」→ 點 Arktis Pro_S 連線。
3. 看 log：
   - 「已配對（鑑權通過）」+ 能讀到目前 ANC 模式 → 鑑權通過。
   - 「配對/鑑權失敗」→ Arktis 可能用了自訂 key，App 路線卡關。
4. 按「切通透 / 切降噪」，確認耳機真的切換（聽環境音變化）。
5. 把 log 截圖回報。

注意：本 App 未經實機驗證，SDK API 用法依官方 headers 與文件撰寫，
建置或執行若出錯，把錯誤訊息貼回來修正。
