//
//  ManagedSettingModel.swift
//  Screen Time
//
//  Created by Maharjan on 07/01/2026.
//

import Foundation
import FamilyControls
import ManagedSettings

private let _MyModel = MyModel()

class MyModel: ObservableObject {
    // Import ManagedSettings to get access to the application shield restriction
    let store = ManagedSettingsStore()
    //@EnvironmentObject var store: ManagedSettingsStore
    
    @Published var selectionToDiscourage: FamilyActivitySelection
    @Published var selectionToEncourage: FamilyActivitySelection
    @Published var savedSelection: [String] = []
    @Published var sessions: [FocusSessionData] = []
    
    init() {
        selectionToDiscourage = FamilyActivitySelection()
        selectionToEncourage = FamilyActivitySelection()
//        fetchApps()
    }
    
    func addApp(name: String){
        savedSelection.append(name)
        saveData()
    }
    
    func deleteAllApps(){
        savedSelection.removeAll()
        saveData()
    }
    
    func saveData() {
        let key = "savedApps"
        UserDefaults.standard.set(savedSelection, forKey: key)
//        fetchApps()
    }
    
    
    class var shared: MyModel {
        return _MyModel
    }
    
    func setShieldRestrictions(selection: FamilyActivitySelection, enable: Bool = false) {
        // Pull the selection out of the app's model and configure the application shield restriction accordingly
        let applications = selection
        if enable {
            // Append new applications without touching already shielded applications
            let newApps = applications.applicationTokens
            if let current = store.shield.applications {
                let unioned = current.union(newApps)
                store.shield.applications = unioned.isEmpty ? nil : unioned
            } else {
                store.shield.applications = newApps.isEmpty ? nil : newApps
            }
            
//            // Append categories as well (union); if you prefer to keep categories separate, adjust accordingly
//            let newCategories = applications.categoryTokens
//            if newCategories.isEmpty {
//                // Do not change existing categories if none provided
//            } else if let currentPolicy = store.shield.applicationCategories {
//                switch currentPolicy {
//                case .all:
//                    // Already shielding all categories; keep as is
//                    break
//                case .specific(let currentSet):
//                    let merged = currentSet.union(newCategories)
//                    store.shield.applicationCategories = merged.isEmpty ? nil : .specific(merged)
//                @unknown default:
//                    // Fallback: set to specific new categories
//                    store.shield.applicationCategories = .specific(newCategories)
//                }
//            } else {
//                store.shield.applicationCategories = .specific(newCategories)
//            }
        } else {
            // Remove only the applications present in `selection`
            if let current = store.shield.applications {
                let updated = current.subtracting(applications.applicationTokens)
                store.shield.applications = updated.isEmpty ? nil : updated
            }
//            // Remove only the categories present in `selection`
//            if let currentPolicy = store.shield.applicationCategories {
//                switch currentPolicy {
//                case .all:
//                    // If currently shielding all, and specific categories are provided to remove, switch to specific minus those
//                    let remaining = Set<ActivityCategoryToken>().subtracting(applications.categoryTokens)
//                    store.shield.applicationCategories = remaining.isEmpty ? nil : .specific(remaining)
//                case .specific(let currentSet):
//                    let updated = currentSet.subtracting(applications.categoryTokens)
//                    store.shield.applicationCategories = updated.isEmpty ? nil : .specific(updated)
//                @unknown default:
//                    store.shield.applicationCategories = nil
//                }
//            }
        }
    }
}
