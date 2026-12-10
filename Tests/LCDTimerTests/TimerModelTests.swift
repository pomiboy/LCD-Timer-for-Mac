import XCTest
@testable import LCDTimer

@MainActor
final class TimerModelTests: XCTestCase {
    func testMinutesFormatUpToOneHour() {
        let model = TimerModel(duration: 3600)
        XCTAssertFalse(model.usesHours)
        XCTAssertEqual(model.displayDigits, [nil, 6, 0, 0, 0])
        XCTAssertEqual(model.displayDots, [false, true])
        XCTAssertEqual(model.litBars, 20)
    }

    func testHoursFormatOverOneHour() {
        let model = TimerModel(duration: 5400, remaining: 50 * 60 + 7)
        XCTAssertTrue(model.usesHours)
        XCTAssertEqual(model.displayDigits, [0, 5, 0, 0, 7])
        XCTAssertEqual(model.displayDots, [true, true])
    }

    func testBarsShrinkProportionally() {
        XCTAssertEqual(TimerModel(duration: 100, remaining: 100).litBars, 20)
        XCTAssertEqual(TimerModel(duration: 100, remaining: 95).litBars, 19)
        XCTAssertEqual(TimerModel(duration: 100, remaining: 94.9).litBars, 19)
        XCTAssertEqual(TimerModel(duration: 100, remaining: 50).litBars, 10)
        XCTAssertEqual(TimerModel(duration: 100, remaining: 0.1).litBars, 1)
        XCTAssertEqual(TimerModel(duration: 100, remaining: 0).litBars, 0)
    }

    func testDisplayRoundsUp() {
        // 59.4초 남으면 올림해서 60초 → 01.00
        XCTAssertEqual(TimerModel(duration: 300, remaining: 59.4).displayDigits, [nil, 0, 1, 0, 0])
        XCTAssertEqual(TimerModel(duration: 300, remaining: 0.3).displayDigits, [nil, 0, 0, 0, 1])
    }

    func testSetDurationClampsAndResets() {
        let model = TimerModel()
        model.setDuration(99 * 3600)
        XCTAssertEqual(model.duration, TimerModel.maxDuration)
        XCTAssertEqual(model.displayDigits, [9, 5, 9, 5, 9])
        model.setDuration(0)
        XCTAssertEqual(model.duration, 1)
    }

    func testRunsPausesAndFinishes() {
        let model = TimerModel()
        model.setDuration(1)
        model.start()
        XCTAssertTrue(model.isRunning)

        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        model.pause()
        let paused = model.remaining
        XCTAssertLessThan(paused, 0.75)
        XCTAssertGreaterThan(paused, 0.4)

        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        XCTAssertEqual(model.remaining, paused, "일시정지 중에는 줄어들면 안 된다")

        model.start()
        RunLoop.main.run(until: Date().addingTimeInterval(0.9))
        XCTAssertFalse(model.isRunning)
        XCTAssertTrue(model.isFinished)
        XCTAssertEqual(model.litBars, 0)

        model.reset()
        XCTAssertFalse(model.isFinished)
        XCTAssertEqual(model.remaining, 1)
        XCTAssertEqual(model.litBars, 20)
    }
}
