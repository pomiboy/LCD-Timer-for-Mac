import AppKit
import Foundation
import Observation

/// 타이머 상태와 시작/정지/리셋 로직
@MainActor
@Observable
final class TimerModel {
    static let barCount = 20
    static let maxDuration: TimeInterval = 9 * 3600 + 59 * 60 + 59

    /// 설정한 시간 (초)
    private(set) var duration: TimeInterval
    /// 남은 시간 (초)
    private(set) var remaining: TimeInterval
    private(set) var isRunning = false
    /// 0이 되어 깜빡이는 중인지
    private(set) var isFinished = false
    /// 깜빡일 때 숫자가 보이는 순간인지
    private(set) var blinkVisible = true

    var isPinned = false

    /// 끝나는 시각. 실행 중에는 이 값으로 남은 시간을 계산해서 시간이 밀리지 않는다.
    @ObservationIgnored private var endDate: Date?
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private var blinkTimer: Timer?

    init(duration: TimeInterval = 60 * 60, remaining: TimeInterval? = nil) {
        self.duration = duration
        self.remaining = remaining ?? duration
    }

    // MARK: - 조작

    func toggle() {
        isRunning ? pause() : start()
    }

    func start() {
        stopBlinking()
        if remaining <= 0 { remaining = duration }
        endDate = Date().addingTimeInterval(remaining)
        isRunning = true
        startTicker()
    }

    func pause() {
        guard isRunning else { return }
        update()
        isRunning = false
        endDate = nil
        stopTicker()
    }

    func reset() {
        pause()
        stopBlinking()
        remaining = duration
    }

    /// 새 시간을 설정하고 정지 상태로 되돌린다.
    func setDuration(_ seconds: TimeInterval) {
        duration = min(max(seconds.rounded(), 1), Self.maxDuration)
        reset()
    }

    // MARK: - 진행

    private func startTicker() {
        stopTicker()
        let timer = Timer(timeInterval: 0.05, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
        RunLoop.main.add(timer, forMode: .common)   // 메뉴를 열어도 멈추지 않게
        ticker = timer
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func update() {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
        if remaining <= 0 && isRunning {
            finish()
        }
    }

    private func finish() {
        isRunning = false
        endDate = nil
        stopTicker()
        isFinished = true
        startBlinking()
    }

    /// 0.5초 간격으로 숫자를 깜빡이고, 처음 3번은 소리를 낸다. 6초 뒤 멈춘다.
    private func startBlinking() {
        var count = 0
        NSSound(named: "Glass")?.play()
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                count += 1
                self.blinkVisible.toggle()
                if count % 2 == 0 && count <= 4 { NSSound(named: "Glass")?.play() }
                if count >= 12 { self.stopBlinking() }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        blinkTimer = timer
    }

    private func stopBlinking() {
        blinkTimer?.invalidate()
        blinkTimer = nil
        blinkVisible = true
        isFinished = false
    }

    // MARK: - 화면 표시

    /// 1시간을 넘게 설정하면 시.분.초, 아니면 분.초
    var usesHours: Bool { duration > 3600 }

    /// 화면에 보여줄 정수 초. 올림해서 시작 직후에도 설정 시간 그대로 보이게 한다.
    private var displaySeconds: Int {
        max(0, Int((remaining - 1e-6).rounded(.up)))
    }

    /// 켜질 막대 수 (남은 비율 × 20, 올림)
    var litBars: Int {
        guard duration > 0 else { return 0 }
        let ratio = remaining / duration
        let bars = Int((ratio * Double(Self.barCount) - 1e-9).rounded(.up))
        return min(max(bars, 0), Self.barCount)
    }

    /// `H . M M . S S` 다섯 칸
    var displayDigits: [Int?] {
        if !blinkVisible { return [nil, nil, nil, nil, nil] }
        let total = displaySeconds
        let seconds = total % 60
        if usesHours {
            let hours = total / 3600
            let minutes = (total % 3600) / 60
            return [hours, minutes / 10, minutes % 10, seconds / 10, seconds % 10]
        } else {
            let minutes = total / 60   // 최대 60
            return [nil, minutes / 10, minutes % 10, seconds / 10, seconds % 10]
        }
    }

    /// [시 뒤의 점, 분 뒤의 점]
    var displayDots: [Bool] {
        blinkVisible ? [usesHours, true] : [false, false]
    }
}
