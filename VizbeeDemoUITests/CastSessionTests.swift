//
//  CastSessionTests.swift
//  VizbeeDemoUITests
//
//  Copyright © Vizbee Inc. All rights reserved.
//

import XCTest

/// Drives cast sessions for the performance runner (performance/run.sh, steps cast and leaks):
/// connects to the TV named in PERF_TV, plays a video on it, disconnects, and prints a timestamped
/// mark at each step. PERF_CYCLES repeats the session; PERF_BEFORE_SECONDS, PERF_CASTING_SECONDS
/// and PERF_AFTER_SECONDS set how long the app stays before connecting, while casting, and after
/// disconnecting. testDiscoveryCycles sends the app to the background and back PERF_CYCLES times, which
/// restarts the active scan, and prints the same marks so the windows match the cast step: "playing" when the
/// scan starts, "disconnected" when it ends, "end" after PERF_AFTER_SECONDS of settling.
final class CastSessionTests: XCTestCase {

    private let app = XCUIApplication()

    override func setUp() {
        super.setUp()
        app.launchEnvironment["PERF_STALL_MS"] = setting("PERF_STALL_MS", "")
        app.launchEnvironment["PERF_MONITOR"] = "1"
    }

    func testCastSession() throws {
        continueAfterFailure = false
        let tv = setting("PERF_TV", "")
        let cycles = Int(setting("PERF_CYCLES", "1")) ?? 1
        app.launch()
        mark("launched", 0)
        hold("PERF_BEFORE_SECONDS", 60)
        for cycle in 1...cycles {
            mark("connect", cycle)
            connect(to: tv)
            mark("connected", cycle)
            app.staticTexts["Big Buck Bunny"].firstMatch.tap()
            play()
            mark("playing", cycle)
            hold("PERF_CASTING_SECONDS", 180)
            mark("disconnect", cycle)
            disconnect()
            mark("disconnected", cycle)
            app.navigationBars.buttons.element(boundBy: 0).tap()
            hold("PERF_AFTER_SECONDS", 180)
            mark("end", cycle)
        }
    }

    func testDiscoveryCycles() throws {
        let cycles = Int(setting("PERF_CYCLES", "10")) ?? 10
        app.launch()
        mark("launched", 0)
        hold("PERF_BEFORE_SECONDS", 60)
        mark("connect", 1)
        for cycle in 1...cycles {
            rescan(cycle)
        }
    }

    private func rescan(_ cycle: Int) {
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 5)
        app.activate()
        mark("playing", cycle)
        hold("PERF_CASTING_SECONDS", 35)
        mark("disconnect", cycle)
        mark("disconnected", cycle)
        hold("PERF_AFTER_SECONDS", 30)
        mark("end", cycle)
    }

    func testScrollHitches() throws {
        continueAfterFailure = false
        app.launch()
        mark("launched", 0)
        hold("PERF_BEFORE_SECONDS", 30)
        measureScrolling()
    }

    private var homeList: XCUIElement {
        app.collectionViews.firstMatch.exists ? app.collectionViews.firstMatch : app.tables.firstMatch
    }

    private func measureScrolling() {
        let list = homeList
        XCTAssertTrue(list.waitForExistence(timeout: 10), "the home list is not showing")
        let segments = Int(setting("PERF_SEGMENTS", "0")) ?? 0
        if segments > 0 {
            for segment in 1...segments {
                mark("prescroll", segment)
                hold("PERF_PRESCROLL_SECONDS", 12)
                mark("scrolling", segment)
                list.swipeUp(velocity: .fast)
                list.swipeDown(velocity: .fast)
                Thread.sleep(forTimeInterval: 1)
                mark("scrolled", segment)
                hold("PERF_POSTSCROLL_SECONDS", 25)
            }
            return
        }
        let options = XCTMeasureOptions()
        options.iterationCount = Int(setting("PERF_ITERATIONS", "10")) ?? 10
        let frameStats = app.staticTexts["perfFrames"]
        XCTAssertTrue(frameStats.waitForExistence(timeout: 10), "the frame monitor label is missing")
        print("PERF_FRAMES before \(frameStats.value as? String ?? "")")
        mark("prescroll", 0)
        hold("PERF_PRESCROLL_SECONDS", 0)
        mark("scrolling", 0)
        measure(metrics: [XCTOSSignpostMetric.scrollingAndDecelerationMetric], options: options) {
            for _ in 0..<3 {
                list.swipeUp(velocity: .fast)
            }
            for _ in 0..<3 {
                list.swipeDown(velocity: .fast)
            }
            Thread.sleep(forTimeInterval: 1)
        }
        mark("scrolled", 0)
        print("PERF_FRAMES after \(frameStats.value as? String ?? "")")
    }

    func testCastingScrollHitches() throws {
        continueAfterFailure = false
        let tv = setting("PERF_TV", "")
        app.launch()
        mark("launched", 0)
        hold("PERF_BEFORE_SECONDS", 30)
        mark("connect", 1)
        connect(to: tv)
        app.staticTexts[setting("PERF_VIDEO", "Big Buck Bunny")].firstMatch.tap()
        tapButton(labelled: "Play")
        hold("PERF_PLAY_SECONDS", 20)
        mark("playing", 1)
        returnHome()
        hold("PERF_SETTLE_SECONDS", 10)
        XCTAssertTrue(isCasting, "the cast session ended before scrolling")
        measureScrolling()
        XCTAssertTrue(isCasting, "the cast session ended while scrolling")
        disconnect()
        mark("disconnected", 1)
    }

    private func returnHome() {
        for _ in 0..<6 {
            if homeList.exists && homeList.cells.count >= 3 && homeList.cells.firstMatch.isHittable {
                return
            }
            closeOverlay()
            Thread.sleep(forTimeInterval: 2)
        }
        XCTFail("could not get back to the home list")
    }

    override func record(_ issue: XCTIssue) {
        print(app.debugDescription)
        super.record(issue)
    }

    private func setting(_ name: String, _ defaultValue: String) -> String {
        ProcessInfo.processInfo.environment[name] ?? defaultValue
    }

    private func hold(_ name: String, _ defaultSeconds: TimeInterval) {
        Thread.sleep(forTimeInterval: TimeInterval(setting(name, "")) ?? defaultSeconds)
    }

    private func mark(_ name: String, _ cycle: Int) {
        print(String(format: "PERF_MARK %@ %d %.3f", name, cycle, Date().timeIntervalSince1970))
    }

    private func waitUntil(_ element: XCUIElement, _ format: String, timeout: TimeInterval, _ message: String) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: format), object: element)
        XCTAssertEqual(XCTWaiter().wait(for: [expectation], timeout: timeout), .completed, message)
    }

    private func tapButton(labelled label: String, timeout: TimeInterval = 10) {
        let button = app.buttons.matching(NSPredicate(format: "label ==[c] %@", label)).firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: timeout), "no button labelled '\(label)'")
        button.tap()
    }

    private func tapDevice(named name: String) {
        let contains = NSPredicate(format: "label CONTAINS[c] %@", name)
        let button = app.buttons.matching(contains).firstMatch
        let cell = app.cells.containing(contains).firstMatch
        let deadline = Date().addingTimeInterval(30)
        while !button.exists && !cell.exists && Date() < deadline {
            Thread.sleep(forTimeInterval: 1)
        }
        let row = button.exists ? button : cell
        XCTAssertTrue(row.exists, "no device named '\(name)' in the device list")
        waitUntil(row, "isHittable == true", timeout: 20, "the device row for '\(name)' cannot be tapped")
        Thread.sleep(forTimeInterval: 1)
        row.tap()
    }

    // MARK: - Google Cast

    private var castButton: XCUIElement {
        app.navigationBars.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Cast '")).firstMatch
    }

    private func connect(to tv: String) {
        castButton.tap()
        tapDevice(named: tv)
        waitUntil(castButton, "label == 'Cast connected'", timeout: 60, "not connected to '\(tv)'")
    }

    private func play() {
        tapButton(labelled: "Play")
        let playPause = app.buttons["MediaButtonTypePlayPauseToggle"].firstMatch
        waitUntil(playPause, "exists == true AND isEnabled == true", timeout: 60, "the video did not start playing on the TV")
    }

    private func disconnect() {
        let stop = app.buttons.matching(NSPredicate(format: "label ==[c] 'Stop casting'")).firstMatch
        castButton.tap()
        if !stop.waitForExistence(timeout: 5) {
            app.buttons.matching(NSPredicate(format: "label == 'Cast connected'")).allElementsBoundByIndex.last?.tap()
        }
        XCTAssertTrue(stop.waitForExistence(timeout: 5), "no Stop casting button")
        stop.tap()
        waitUntil(castButton, "label == 'Cast not connected'", timeout: 30, "still connected after Stop casting")
    }

    private var isCasting: Bool {
        castButton.label == "Cast connected"
    }

    private func closeOverlay() {
        let close = app.buttons.matching(NSPredicate(format: "identifier == 'MediaButtonTypeClose' OR label ==[c] 'Close' OR label ==[c] 'Dismiss'")).firstMatch
        if close.exists {
            close.tap()
        } else if app.navigationBars.buttons.element(boundBy: 0).exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            app.swipeDown(velocity: .fast)
        }
    }
}
