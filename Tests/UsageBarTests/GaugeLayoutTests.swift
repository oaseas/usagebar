import Foundation
import Testing
@testable import UsageBar

@Test func layoutCycleRespectsWidth() {
    #expect(GaugeLayout.fiveHour.next(width: 120) == .weekly)
    #expect(GaugeLayout.weekly.next(width: 180) == .fiveHour)
    #expect(GaugeLayout.weekly.next(width: 260) == .both)
    #expect(GaugeLayout.both.next(width: 320) == .countdown)
    #expect(GaugeLayout.countdown.next(width: 400) == .fiveHour)
    #expect(GaugeLayout.countdown.fitted(width: 120) == .fiveHour)
}
@Test func countdownHandlesMissingDueAndHours() {
    let now = Date(timeIntervalSince1970: 1000)
    #expect(GaugeLayout.countdownText(reset: nil, now: now) == "--:--:--")
    #expect(GaugeLayout.countdownText(reset: now.addingTimeInterval(-3), now: now) == "00:00:00")
    #expect(GaugeLayout.countdownText(reset: now.addingTimeInterval(8096), now: now) == "02:14:56")
}

@Test func updatesNeverDowngradeOrInstallPrereleaseVersions() {
    #expect(AppUpdater.isNewer("v0.5.0", than: "0.4.2"))
    #expect(!AppUpdater.isNewer("v0.4.0", than: "0.4.2"))
    #expect(!AppUpdater.isNewer("v0.4.2", than: "0.4.2"))
    #expect(!AppUpdater.isNewer("v0.5.0-beta", than: "0.4.2"))
}

@Test func claudeMonitoringIsDisabled() async {
    await #expect(throws: (any Error).self) { try await ClaudeUsageProvider().fetchUsage() }
}

@Test func weeklyCountdownSwitchesAt24Hours() {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let reset = now.addingTimeInterval(86_400)
    #expect(GaugeLayout.weeklyCountdownText(reset: reset, now: now) == "1d · " + reset.formatted(.dateTime.month(.abbreviated).day()))
    #expect(GaugeLayout.weeklyCountdownText(reset: reset, now: now.addingTimeInterval(0.25)) == "23:59:59")
    #expect(GaugeLayout.weeklyCountdownText(reset: reset, now: reset.addingTimeInterval(1)) == "00:00:00")
}
