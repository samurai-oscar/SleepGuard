# SleepGuard Browser (GitHub Actions 自動打包版)

本專案已內建 `project.yml`（XcodeGen）與 `.github/workflows/build-ios.yml`，上傳至 GitHub 即可自動在雲端 macOS 主機編譯並產出未簽章的 `SleepGuardBrowser.ipa`。

## 使用步驟（Windows 電腦也適用）

1. 登入 GitHub，建立一個新的 Repository（公開 Public 帳號可免費無限次使用 GitHub Actions）。
2. 將本資料夾內的所有檔案（包含隱藏資料夾 `.github`）推送或上傳到該 Repository 的 `main` 分支。
3. 點選上方分頁 **Actions**，等待 `Build Unsigned iOS IPA` 執行完成（約 2～4 分鐘，變成綠色勾勾）。
4. 點進該次執行紀錄，拉到最下方 **Artifacts** 區塊，下載 `SleepGuardBrowser-iOS-IPA` 並解壓縮取得 `SleepGuardBrowser.ipa`。
5. 在電腦下載免費工具 **Sideloadly**，接上 iPhone，拖入 `.ipa` 並登入你的 Apple ID 即可簽章安裝到手機上。
   （安裝後請至 iPhone 的「設定 > 一般 > VPN 與裝置管理」信任開發者憑證即可開啟。）
