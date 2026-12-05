# SleepGuard Browser (iOS 原始碼套件)

## 使用方式（透過 Mac + Xcode 安裝至 iPhone）

1. 在 Mac 上開啟 **Xcode**，點選 **Create New Project** -> **iOS** -> **App**。
2. Product Name 輸入 `SleepGuardBrowser`，Interface 選擇 **SwiftUI**，Language 選擇 **Swift**。
3. 將本資料夾內的 5 個 `.swift` 檔案拖曳進 Xcode 專案中（覆蓋原本自動產生的 `ContentView.swift` 與 App 入口檔）。
4. 點選專案設定的 **Info** 分頁，新增鍵值 `Privacy - Camera Usage Description`（或參考附檔 `Info.plist`），填入相機權限說明。
5. 在 **Signing & Capabilities** 登入你的免費 Apple ID 作為 Team。
6. 接上支援 Face ID 的實體 iPhone，按下左上角 **Run (▶)** 即可直接安裝到手機上使用。
