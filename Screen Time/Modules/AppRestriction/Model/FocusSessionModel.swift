//
//  FocusSessionModel.swift
//  Screen Time
//
//  Created by Assistant on 10/01/2026.
//

import Foundation
import FamilyControls
import ManagedSettings

struct FocusSessionData: Identifiable, Codable {
    var id: UUID = UUID()
    
    var title: String
    // Time limit in minutes for this session
    var timeLimitMinutes: Int
    // Apps/categories to encourage during this session
    var selectionToEncourage: FamilyActivitySelection
    // Whether this session is currently enabled
    var isEnabled: Bool
    // An associated application token for quick reference (optional if not used)
    var token: ApplicationToken?
    // The date/time up to which this session's apps should remain locked (nil means no lock deadline)
    var lockedUpTo: Date?
    
    var isBlockMode: Bool
    
    init(timeLimitMinutes: Int,
         title: String,
         selectionToEncourage: FamilyActivitySelection,
         isEnabled: Bool,
         token: ApplicationToken? = nil,
         lockedUpTo: Date? = nil,
         isBlockMode: Bool) {
        self.timeLimitMinutes = timeLimitMinutes
        self.title = title
        self.selectionToEncourage = selectionToEncourage
        self.isEnabled = isEnabled
        self.token = token
        self.lockedUpTo = lockedUpTo
        self.isBlockMode = isBlockMode
    }
}

class FocusSessionStore {
    // Switch to your app group if you need cross-target sharing
    // private static let defaults = UserDefaults(suiteName: "group.com.parent.Screen-Time")!
    private var defaults = UserDefaults.standard
    private let sessionsKey = "focusSessions.plist"
    
    class var shared: FocusSessionStore {
        return _focusStore
    }
    
    public func save(_ sessions: [FocusSessionData]) {
        do {
            let data = try PropertyListEncoder().encode(sessions)
            defaults.set(data, forKey: sessionsKey)
        } catch {
            print("[FocusSessionStore] Failed to encode sessions: \(error)")
        }
    }
    
    public func load() -> [FocusSessionData] {
        guard let data = defaults.data(forKey: sessionsKey) else { return [] }
        do {
            return try PropertyListDecoder().decode([FocusSessionData].self, from: data)
        } catch {
            print("[FocusSessionStore] Failed to decode sessions: \(error)")
            return []
        }
    }
    
    public func add(_ session: FocusSessionData) {
        var current = load()
        current.append(session)
        save(current)
    }
    
    /// Toggle `isEnabled` for a session with the given id and persist the change
    public func setEnabled(for id: UUID, to newValue: Bool) {
        var sessions = load()
        if let idx = sessions.firstIndex(where: { $0.id == id }) {
            sessions[idx].isEnabled = newValue
            save(sessions)
            // Optionally mirror the state in UserDefaults for quick lookups, matching the caller usage
            defaults.set(newValue, forKey: "session_\(id)_isEnabled")
        } else {
            print("[FocusSessionStore] setEnabled: No session found with id \(id)")
        }
    }
    
    /// Update `lockedUpTo` for a session with the given id and persist the change
    public func setLockedUpTo(for id: UUID, to date: Date?) {
        var sessions = load()
        if let idx = sessions.firstIndex(where: { $0.id == id }) {
            sessions[idx].lockedUpTo = date
            save(sessions)
        } else {
            print("[FocusSessionStore] setLockedUpTo: No session found with id \(id)")
        }
    }
    
    public func saveLockedUpTo(for id: UUID, to date: Date) {
        setLockedUpTo(for: id, to: date)
        // Optional: mirror in UserDefaults for quick lookup
        defaults.set(date.timeIntervalSince1970, forKey: "session_\(id)_lockedUpTo")
    }

    /// Remove the locked deadline for a session and persist the change
    public func removeLockedUpTo(for id: UUID) {
        setLockedUpTo(for: id, to: nil)
        // Optional: remove the mirrored quick lookup value
        defaults.removeObject(forKey: "session_\(id)_lockedUpTo")
    }
    
    public func clear() {
        defaults.removeObject(forKey: sessionsKey)
    }
    
    public func clearAllSessions() {
        defaults.removeObject(forKey: sessionsKey)
        // Optionally ensure changes are written promptly (mostly for older platforms)
        defaults.synchronize()
    }
}

private let _focusStore = FocusSessionStore()
