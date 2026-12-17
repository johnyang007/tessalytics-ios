import Security
import XCTest
@testable import Tessalytics

@MainActor
final class UpgradeCleanupTests: XCTestCase {
    func testTheTeslaTokenIsDeletedFromThisDeviceAndFromICloud() throws {
        let query = LegacyTeslaTokenCleanup.query
        XCTAssertEqual(query[kSecAttrService as String] as? String, "com.echocool.Tessalytics.owner-api-credentials")
        XCTAssertEqual(
            query[kSecAttrSynchronizable as String] as? String,
            kSecAttrSynchronizableAny as String,
            "Without this the Keychain reports success and leaves the synced token in the account"
        )
        XCTAssertNil(query[kSecAttrAccount as String], "Every account under the service goes")
    }

    func testTheTokenIsDeletedOnceWhenItWorks() {
        for status in [errSecSuccess, errSecItemNotFound] {
            let defaults = TestSupport.defaults()
            var attempts = 0
            let cleanup = LegacyTeslaTokenCleanup(defaults: defaults) { _ in attempts += 1; return status }
            cleanup.runIfNeeded()
            cleanup.runIfNeeded()
            XCTAssertEqual(attempts, 1, "Nothing left to delete counts as done")
        }
    }

    func testAFailedDeletionIsTriedAgainAtTheNextLaunch() {
        let defaults = TestSupport.defaults()
        var answers = [errSecInteractionNotAllowed, errSecSuccess]
        var attempts = 0
        let cleanup = LegacyTeslaTokenCleanup(defaults: defaults) { _ in
            attempts += 1
            return answers.removeFirst()
        }
        cleanup.runIfNeeded()
        XCTAssertFalse(defaults.bool(forKey: LegacyTeslaTokenCleanup.completedKey))
        cleanup.runIfNeeded()
        cleanup.runIfNeeded()
        XCTAssertEqual(attempts, 2)
    }

    func testTheHomeScreenOrderIsForgotten() {
        let defaults = TestSupport.defaults()
        defaults.set("hero,destinations", forKey: "dashboardCardOrder")
        LegacyPreferencesCleanup(defaults: defaults).runIfNeeded()
        XCTAssertNil(defaults.object(forKey: "dashboardCardOrder"))
    }

    func testAlertsScheduledByTheOldVersionAreCancelledOnce() async throws {
        let defaults = TestSupport.defaults()
        let center = RecordingNotificationCenter()
        for identifier in LegacyNotificationCleanup.retiredIdentifiers {
            try await center.add(.init(id: identifier, title: "", body: "", delay: 60, fingerprint: ""))
        }
        defaults.set("low-battery-3", forKey: "intelligence.notification.fingerprint.tessalytics.low-battery")
        defaults.set("x", forKey: "intelligence.notification.fingerprint.tessalytics.insight.efficiency-change")
        let current = "intelligence.notification.fingerprint.tessalytics.\(UUID().uuidString).1.low-battery"
        defaults.set("kept", forKey: current)

        LegacyNotificationCleanup(defaults: defaults).runIfNeeded(on: center)

        XCTAssertEqual(center.pending, [])
        XCTAssertNil(defaults.string(forKey: "intelligence.notification.fingerprint.tessalytics.low-battery"))
        XCTAssertNil(defaults.string(forKey: "intelligence.notification.fingerprint.tessalytics.insight.efficiency-change"))
        XCTAssertEqual(defaults.string(forKey: current), "kept")
    }
}
