import SwiftUI
import ARKit
import Combine

enum GuardState: Equatable {
    case idle
    case monitoring
    case countingDown(Int)
    case sleeping
}

class SleepGuardManager: NSObject, ObservableObject, ARSessionDelegate {
    @Published var isScheduleEnabled: Bool = true
    @Published var startTime: Date = Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date()
    @Published var endTime: Date = Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date()
    @Published var checkIntervalSeconds: Double = 120
    @Published var countdownSeconds: Int = 15
    @Published var onlyWhenCharging: Bool = false

    @Published var state: GuardState = .idle
    @Published var isSamplingNow: Bool = false
    @Published var lastStatusMessage: String = "待機中"

    var onTriggerSleep: (() -> Void)?

    private let arSession = ARSession()
    private var scheduleTimer: Timer?
    private var sampleTimer: Timer?
    private var countdownTimer: Timer?

    private var detectedAwakeInCurrentSample = false
    private var consecutiveSleepCount = 0
    private var savedBrightness: CGFloat = UIScreen.main.brightness

    override init() {
        super.init()
        arSession.delegate = self
        UIDevice.current.isBatteryMonitoringEnabled = true
        startScheduleLoop()
    }

    func startScheduleLoop() {
        scheduleTimer?.invalidate()
        evaluateSchedule()
        scheduleTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.evaluateSchedule()
        }
    }

    func evaluateSchedule() {
        guard isScheduleEnabled else {
            stopMonitoring(reason: "守護已關閉")
            return
        }

        if onlyWhenCharging {
            let batteryState = UIDevice.current.batteryState
            if batteryState != .charging && batteryState != .full {
                stopMonitoring(reason: "未充電，暫停守護")
                return
            }
        }

        if isWithinSchedule() {
            if state == .idle {
                startMonitoring()
            }
        } else {
            if state == .monitoring {
                stopMonitoring(reason: "非排程時段")
            }
        }
    }

    private func isWithinSchedule(now: Date = Date()) -> Bool {
        let cal = Calendar.current
        let nowMins = cal.component(.hour, from: now) * 60 + cal.component(.minute, from: now)
        let startMins = cal.component(.hour, from: startTime) * 60 + cal.component(.minute, from: startTime)
        let endMins = cal.component(.hour, from: endTime) * 60 + cal.component(.minute, from: endTime)

        if startMins <= endMins {
            return nowMins >= startMins && nowMins <= endMins
        } else {
            return nowMins >= startMins || nowMins <= endMins
        }
    }

    func startMonitoring() {
        state = .monitoring
        consecutiveSleepCount = 0
        lastStatusMessage = "排程守護中"
        UIApplication.shared.isIdleTimerDisabled = true

        sampleTimer?.invalidate()
        sampleTimer = Timer.scheduledTimer(withTimeInterval: checkIntervalSeconds, repeats: true) { [weak self] _ in
            self?.runSingleFaceSample()
        }
    }

    func stopMonitoring(reason: String) {
        sampleTimer?.invalidate()
        countdownTimer?.invalidate()
        arSession.pause()
        isSamplingNow = false
        state = .idle
        lastStatusMessage = reason
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func runSingleFaceSample() {
        guard state == .monitoring, ARFaceTrackingConfiguration.isSupported else {
            lastStatusMessage = "此裝置不支援 TrueDepth 感測器"
            return
        }

        detectedAwakeInCurrentSample = false
        isSamplingNow = true
        lastStatusMessage = "紅外線抽查中..."

        let config = ARFaceTrackingConfiguration()
        config.isLightEstimationEnabled = false
        arSession.run(config, options: [.resetTracking, .removeExistingAnchors])

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self, self.state == .monitoring else { return }
            self.arSession.pause()
            self.isSamplingNow = false

            if self.detectedAwakeInCurrentSample {
                self.consecutiveSleepCount = 0
                self.lastStatusMessage = "偵測到雙眼清醒"
            } else {
                self.consecutiveSleepCount += 1
                self.lastStatusMessage = "未偵測到清醒雙眼 (\(self.consecutiveSleepCount)/2)"
                if self.consecutiveSleepCount >= 2 {
                    self.startCountdown()
                }
            }
        }
    }

    func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        for anchor in anchors {
            guard let faceAnchor = anchor as? ARFaceAnchor else { continue }
            let leftBlink = faceAnchor.blendShapes[.eyeBlinkLeft]?.floatValue ?? 1.0
            let rightBlink = faceAnchor.blendShapes[.eyeBlinkRight]?.floatValue ?? 1.0

            if leftBlink < 0.65 || rightBlink < 0.65 {
                detectedAwakeInCurrentSample = true
            }
        }
    }

    func startCountdown() {
        sampleTimer?.invalidate()
        savedBrightness = UIScreen.main.brightness
        UIScreen.main.brightness = 0.1

        var remaining = countdownSeconds
        state = .countingDown(remaining)

        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            remaining -= 1
            if remaining <= 0 {
                timer.invalidate()
                self.enterSleepMode()
            } else {
                self.state = .countingDown(remaining)
            }
        }
    }

    func cancelCountdown() {
        countdownTimer?.invalidate()
        UIScreen.main.brightness = savedBrightness
        consecutiveSleepCount = 0
        startMonitoring()
    }

    func enterSleepMode() {
        state = .sleeping
        lastStatusMessage = "已進入休眠省電"
        UIScreen.main.brightness = 0.0
        onTriggerSleep?()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func wakeUpFromSleep() {
        UIScreen.main.brightness = savedBrightness
        startMonitoring()
    }
}
