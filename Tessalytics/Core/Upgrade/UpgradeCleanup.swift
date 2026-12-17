import Foundation
import Security
import UserNotifications

/// Work owed to people upgrading from 1.x, done once each.
///
/// Deleting a feature's code leaves behind whatever it stored. Each step here
/// removes one such leftover, records that it succeeded, and never runs again.
/// Kept apart from the features themselves so that it outlives them: it stays
/// until the end of 2.x.
enum UpgradeCleanup {
    static func run(defaults: UserDefaults) {
        LegacyTeslaTokenCleanup(defaults: defaults).runIfNeeded()
        LegacyPreferencesCleanup(defaults: defaults).runIfNeeded()
    }
}

/// Deletes the Tesla account token that 1.x could store.
///
/// It is a refresh token that can unlock and start the car, and it syncs through
/// iCloud Keychain. Removing only the code that used it would leave it in the
/// owner's account for good, with nothing left in the app able to delete it.
struct LegacyTeslaTokenCleanup {
    static let service = "com.echocool.Tessalytics.owner-api-credentials"
    static let completedKey = "upgrade.2.0.owner-token-removed"

    let defaults: UserDefaults
    /// Injected so a test can observe the query and choose the answer.
    var delete: (CFDictionary) -> OSStatus = { SecItemDelete($0) }

    /// Every item under the service, on this device and in iCloud. Without
    /// `kSecAttrSynchronizableAny` the Keychain matches device-only items and
    /// reports success while the synchronised one stays.
    static var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrSynchronizable as String: kSecAttrSynchronizableAny
        ]
    }

    func runIfNeeded() {
        guard !defaults.bool(forKey: Self.completedKey) else { return }
        run()
    }

    /// Marks itself done only when the token is known to be gone. A locked
    /// Keychain at launch is an ordinary failure, and means trying again.
    @discardableResult
    func run() -> Bool {
        let status = delete(Self.query as CFDictionary)
        let removed = status == errSecSuccess || status == errSecItemNotFound
        if removed { defaults.set(true, forKey: Self.completedKey) }
        return removed
    }
}

/// Clears settings whose screens no longer exist.
struct LegacyPreferencesCleanup {
    static let completedKey = "upgrade.2.0.preferences-cleared"
    static let retiredKeys = ["dashboardCardOrder"]

    let defaults: UserDefaults

    func runIfNeeded() {
        guard !defaults.bool(forKey: Self.completedKey) else { return }
        Self.retiredKeys.forEach(defaults.removeObject(forKey:))
        defaults.set(true, forKey: Self.completedKey)
    }
}

/// Cancels alerts scheduled under identifiers that did not name a vehicle.
///
/// A "charge complete" scheduled by 1.x would otherwise still fire, and nothing
/// in 2.0 would recognise the identifier to replace or cancel it.
struct LegacyNotificationCleanup {
    static let completedKey = "upgrade.2.0.notifications-rescoped"
    static let retiredIdentifiers = [
        "tessalytics.low-battery",
        "tessalytics.charge-complete",
        "tessalytics.software-update"
    ]
    static let retiredFingerprintPrefixes = [
        "intelligence.notification.fingerprint.tessalytics.low-battery",
        "intelligence.notification.fingerprint.tessalytics.charge-complete",
        "intelligence.notification.fingerprint.tessalytics.software-update",
        "intelligence.notification.fingerprint.tessalytics.insight."
    ]

    let defaults: UserDefaults

    func runIfNeeded(on center: any NotificationScheduling) {
        guard !defaults.bool(forKey: Self.completedKey) else { return }
        center.removePending(identifiers: Self.retiredIdentifiers)
        for key in defaults.dictionaryRepresentation().keys
        where Self.retiredFingerprintPrefixes.contains(where: key.hasPrefix) {
            defaults.removeObject(forKey: key)
        }
        defaults.set(true, forKey: Self.completedKey)
    }
}
