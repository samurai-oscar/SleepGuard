import SwiftUI

struct ContentView: View {
    @StateObject private var guardManager = SleepGuardManager()
    @StateObject private var webVM = WebViewModel()
    @State private var inputURL: String = "https://m.youtube.com"
    @State private var showSettings: Bool = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    TextField("輸入網址", text: $inputURL, onCommit: {
                        webVM.loadURL(inputURL)
                    })
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)

                    HStack(spacing: 4) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 8, height: 8)
                        Text(guardManager.isSamplingNow ? "偵測中" : (guardManager.state == .monitoring ? "守護中" : "待機"))
                            .font(.caption2)
                            .bold()
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)

                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title3)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        BookmarkChip(title: "YouTube", url: "https://m.youtube.com", webVM: webVM, inputURL: $inputURL)
                        BookmarkChip(title: "Twitch", url: "https://m.twitch.tv", webVM: webVM, inputURL: $inputURL)
                        BookmarkChip(title: "Bilibili", url: "https://m.bilibili.com", webVM: webVM, inputURL: $inputURL)
                        BookmarkChip(title: "立即測試抽查", url: nil, webVM: webVM, inputURL: $inputURL) {
                            guardManager.runSingleFaceSample()
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 6)
                }

                WebViewContainer(viewModel: webVM)

                HStack {
                    Button(action: { webVM.webView.goBack() }) {
                        Image(systemName: "chevron.backward")
                    }.disabled(!webVM.canGoBack)

                    Spacer()
                    Text(guardManager.lastStatusMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()

                    Button(action: { webVM.webView.goForward() }) {
                        Image(systemName: "chevron.forward")
                    }.disabled(!webVM.canGoForward)

                    Button(action: { webVM.webView.reload() }) {
                        Image(systemName: "arrow.clockwise")
                    }.padding(.leading, 16)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color(.systemBackground))
            }

            if case .countingDown(let remaining) = guardManager.state {
                Color.black.opacity(0.82)
                    .ignoresSafeArea()
                    .onTapGesture { guardManager.cancelCountdown() }

                VStack(spacing: 20) {
                    Image(systemName: "moon.zzz.fill")
                        .font(.system(size: 56))
                        .foregroundColor(.yellow)

                    Text("偵測到您可能已入睡")
                        .font(.title2).bold()
                        .foregroundColor(.white)

                    Text("\(remaining)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)

                    Text("秒後將暫停影片並進入休眠")
                        .foregroundColor(.white.opacity(0.8))

                    Button(action: { guardManager.cancelCountdown() }) {
                        Text("我還醒著（點擊取消）")
                            .font(.headline)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(25)
                    }
                    .padding(.top, 10)
                }
            }

            if guardManager.state == .sleeping {
                Color.black
                    .ignoresSafeArea()
                    .onTapGesture(count: 2) {
                        guardManager.wakeUpFromSleep()
                    }
                    .overlay(
                        Text("已自動暫停影音並準備鎖屏\n點兩下喚醒瀏覽器")
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.18))
                    )
            }
        }
        .onAppear {
            guardManager.onTriggerSleep = {
                webVM.pauseAllMedia()
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(manager: guardManager)
        }
    }

    private var statusColor: Color {
        switch guardManager.state {
        case .monitoring: return guardManager.isSamplingNow ? .orange : .green
        case .countingDown: return .yellow
        case .sleeping: return .purple
        case .idle: return .gray
        }
    }
}

struct BookmarkChip: View {
    let title: String
    let url: String?
    @ObservedObject var webVM: WebViewModel
    @Binding var inputURL: String
    var customAction: (() -> Void)? = nil

    var body: some View {
        Button(action: {
            if let action = customAction {
                action()
            } else if let url = url {
                inputURL = url
                webVM.loadURL(url)
            }
        }) {
            Text(title)
                .font(.caption).bold()
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(.tertiarySystemFill))
                .cornerRadius(14)
        }
    }
}
