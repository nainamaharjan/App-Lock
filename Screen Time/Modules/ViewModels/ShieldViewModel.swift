//
//  ShieldViewModel.swift
//  Screen Time
//
//  Created by Maharjan on 26/12/2025.
//
//

import Foundation
import FamilyControls
import ManagedSettings
import os.log

private let logger = Logger(subsystemName: "ShieldViewModel", category: "ViewModel")

class ShieldViewModel: ObservableObject {
    
    @Published var isShieldEnabled = false
    
    @Published var familyActivitySelection = FamilyActivitySelection()
    
    private let store = ManagedSettingsStore.shared
    
    func toggleShield() {
        if isShieldEnabled {
            disableShield()
        } else {
            enableShield()
        }
//        isShieldEnabled.toggle()
    }
    
    func enableShield() {
        store.shield(familyActivitySelection: familyActivitySelection)
    }

    func disableShield() {
        store.shield(familyActivitySelection: FamilyActivitySelection())
    }
    
    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            logger.error("Failed to get authorization: \(error)")
        }
    }
}

