//
//  RestrictionViewModel.swift
//  Screen Time
//
//  Created by Maharjan on 10/01/2026.
//

import SwiftUI
import FamilyControls

class RestrictionViewModel: ObservableObject {
    @Published var inRestrictionMode = false
    @Published var startHour = 0
    @Published var startMin = 0
    @Published var endHour = 0
    @Published var endMins = 0
    @Published var startTime = ""
    @Published var endTime = ""
    @Published var sessionName = "Session"
    @Published var duration = 2
    
    @Published var currentSession: FocusSessionData?
    
    @Published var allSessions: [FocusSessionData] = []
    
    @Published var selectedBlockModeSession: FocusSessionData?
    
    func getAllSessions() {
        allSessions = FocusSessionStore.shared.load()
        print("all sessions count: \(allSessions.count)")
    }
    
    func addSession(selectionToEncourage: FamilyActivitySelection, title: String, isBlockModel: Bool, duration: Int) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle = trimmedTitle.isEmpty ? "New Session" : trimmedTitle
        let newSession = FocusSessionData(timeLimitMinutes: duration, title: finalTitle, selectionToEncourage: selectionToEncourage, isEnabled: false, isBlockMode: isBlockModel)
        FocusSessionStore.shared.add(newSession)
    }
    
    func getSoftModeCount() -> Int {
            allSessions.filter { !$0.isBlockMode && $0.isEnabled }.count
    }
    
    func getBlockModeCount() -> Int {
            allSessions.filter { $0.isBlockMode && $0.isEnabled }.count
    }
}
