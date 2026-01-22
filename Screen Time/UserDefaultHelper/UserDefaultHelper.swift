//
//  UserDefaultHelper.swift
//  Screen Time
//
//  Created by Maharjan on 04/01/2026.
//

import Foundation

final class UserDefaultHelper {
    // MARK: - Singleton
    static let shared: UserDefaultHelper = {
        let appGroupID = "group.com.parent.Screen-Time"
        let defaults = UserDefaults(suiteName: appGroupID) ?? .standard
        return UserDefaultHelper(defaults: defaults)
    }()

    private let defaults: UserDefaults

    // Private init so callers use the shared instance.
    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Keys
    enum Key: String {
        case isLocked = "isLocked"
        case selectedHours = "selectedHours"
        case selectedMinutes = "selectedMinutes"
        case lockedUntil = "lockedUntil"
    }

    // MARK: - Typed Accessors

    /// Indicates whether the app (or a feature) is locked.
    /// Defaults to `false` if not previously set.
    var isLocked: Bool {
        get { defaults.bool(forKey: Key.isLocked.rawValue) }
        set { defaults.set(newValue, forKey: Key.isLocked.rawValue) }
    }
    
    /// The selected hours for the time limit. Defaults to 0.
    var selectedHours: Int {
        get { defaults.integer(forKey: Key.selectedHours.rawValue) }
        set { defaults.set(newValue, forKey: Key.selectedHours.rawValue) }
    }

    /// The selected minutes for the time limit. Defaults to 0.
    var selectedMinutes: Int {
        get { defaults.integer(forKey: Key.selectedMinutes.rawValue) }
        set { defaults.set(newValue, forKey: Key.selectedMinutes.rawValue) }
    }

    /// Convenience combined duration in seconds (hours * 3600 + minutes * 60).
    /// Setting this splits back into hours and minutes.
    var selectedDuration: Int {
        get { (selectedHours * 3600) + (selectedMinutes * 60) }
        set {
            let hours = max(0, newValue / 3600)
            let minutes = max(0, (newValue % 3600) / 60)
            selectedHours = hours
            selectedMinutes = minutes
        }
    }
    
    /// Absolute time when the lock should expire. Store as Unix timestamp.
    /// Use `nil` to indicate no expiry (manual/indefinite lock).
    var lockedUntil: Date? {
        get {
            let interval = defaults.double(forKey: Key.lockedUntil.rawValue)
            return interval > 0 ? Date(timeIntervalSince1970: interval) : nil
        }
        set {
            if let date = newValue {
                defaults.set(date.timeIntervalSince1970, forKey: Key.lockedUntil.rawValue)
            } else {
                defaults.removeObject(forKey: Key.lockedUntil.rawValue)
            }
        }
    }
}

