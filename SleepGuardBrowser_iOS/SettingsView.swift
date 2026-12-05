import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager: SleepGuardManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("工作排程")) {
                    Toggle("啟用夜間防睡著守護", isOn: $manager.isScheduleEnabled)
                        .onChange(of: manager.isScheduleEnabled) { _ in manager.evaluateSchedule() }

                    DatePicker("開始時間", selection: $manager.startTime, displayedComponents: .hourAndMinute)
                        .onChange(of: manager.startTime) { _ in manager.evaluateSchedule() }

                    DatePicker("結束時間", selection: $manager.endTime, displayedComponents: .hourAndMinute)
                        .onChange(of: manager.endTime) { _ in manager.evaluateSchedule() }

                    Toggle("僅在充電時啟用", isOn: $manager.onlyWhenCharging)
                        .onChange(of: manager.onlyWhenCharging) { _ in manager.evaluateSchedule() }
                }

                Section(header: Text("偵測與提醒參數")) {
                    Picker("紅外線抽查間隔", selection: $manager.checkIntervalSeconds) {
                        Text("10 秒（快速測試用）").tag(10.0)
                        Text("1 分鐘").tag(60.0)
                        Text("2 分鐘（推薦）").tag(120.0)
                        Text("5 分鐘").tag(300.0)
                    }
                    .onChange(of: manager.checkIntervalSeconds) { _ in
                        if manager.state == .monitoring { manager.startMonitoring() }
                    }

                    Picker("倒數取消緩衝", selection: $manager.countdownSeconds) {
                        Text("10 秒").tag(10)
                        Text("15 秒").tag(15)
                        Text("30 秒").tag(30)
                    }
                }
            }
            .navigationTitle("防睡著設定")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
