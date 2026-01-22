//
//  UsageViewModel.swift
//  Screen Time
//
//  Created by Maharjan on 26/12/2025.
//

import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings
import os.log

@MainActor
final class UsageViewModel: ObservableObject {
    @Published var totalTodaySeconds: TimeInterval = 0
    @Published var perAppToday: [(bundleIdentifier: String, displayName: String, seconds: TimeInterval)] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    let filter: DeviceActivityFilter

    private let logger = Logger(subsystem: "ScreenTime", category: "Usage")
    private let appGroupIdentifier = "group.com.parent.Screen-Time" // TODO: Set to your real App Group ID
    
    init(filter: DeviceActivityFilter) {
        self.filter = filter
    }

    func refreshToday() async {
        isLoading = true
        defer { isLoading = false }

        do {
            // Ensure we have authorization first
            var status = AuthorizationCenter.shared.authorizationStatus
            if status != .approved {
                do {
                    try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                    status = AuthorizationCenter.shared.authorizationStatus
                } catch {
                    logger.error("Failed to request Screen Time authorization: \(error.localizedDescription)")
                    errorMessage = "Failed to request Screen Time access."
                    return
                }
            }

            guard status == .approved else {
                logger.error("Screen Time authorization not approved. Status: not approved")
                errorMessage = "Screen Time access not authorized."
                return
            }

            let start = Date().startOfToday
            let end = Date()

            // Fetch activity data for the day. This uses DeviceActivity APIs to read usage.
            // In practice, you define the categories and apps of interest; here we’ll fetch broadly
            // and then aggregate by bundle identifier.

            // DeviceActivityReport is usually produced by the extension, but you can still fetch
            // activity entries via DeviceActivity APIs in the app for the current user’s device.

            // Pseudocode for fetching sessions/usage:
            // NOTE: Replace this with your existing report infrastructure or the specific
            // DeviceActivity APIs you’re using to collect activity data.
            let entries = try await fetchActivityEntries(from: start, to: end)

            // Aggregate totals
            var total: TimeInterval = 0
            var perApp: [String: TimeInterval] = [:]
            var nameCache: [String: String] = [:]

            for entry in entries {
                total += entry.duration
                perApp[entry.bundleIdentifier, default: 0] += entry.duration
                if nameCache[entry.bundleIdentifier] == nil {
                    nameCache[entry.bundleIdentifier] = entry.displayName
                }
            }

            totalTodaySeconds = total
            perAppToday = perApp
                .map { (bundle, seconds) in
                    (bundleIdentifier: bundle, displayName: nameCache[bundle] ?? bundle, seconds: seconds)
                }
                .sorted { $0.seconds > $1.seconds }

        } catch {
            logger.error("Failed to refresh today usage: \(error.localizedDescription)")
            errorMessage = "Failed to load screen time."
        }
    }

    // MARK: Replace with your app’s actual fetching logic
    struct ActivityEntry: Codable {
        let bundleIdentifier: String
        let displayName: String
        let duration: TimeInterval
        let startDate: Date?
        let endDate: Date?
    }

    private func fetchActivityEntries(from start: Date, to end: Date) async throws -> [ActivityEntry] {
        // Expect the report extension to write JSON-encoded entries into shared defaults under a known key.
        // Configure your App Group identifier above and ensure the extension writes to the same key.
        let key = "DeviceActivityEntries"
        guard let defaults = UserDefaults(suiteName: appGroupIdentifier) else {
            logger.error("Unable to open shared UserDefaults for app group: \(self.appGroupIdentifier)")
            return []
        }
        guard let data = defaults.data(forKey: key) else {
            logger.debug("No shared device activity entries found for key: \(key)")
            return []
        }
        do {
            let allEntries = try JSONDecoder().decode([ActivityEntry].self, from: data)
            // Filter by the requested time window if start/end dates are available; otherwise return all.
            let filtered = allEntries.filter { entry in
                guard let s = entry.startDate, let e = entry.endDate else { return true }
                return e > start && s < end
            }
            return filtered
        } catch {
            logger.error("Failed to decode shared device activity entries: \(error.localizedDescription)")
            return []
        }
    }
}

extension Date {
    var startOfToday: Date {
        Calendar.current.startOfDay(for: self)
    }
}

let start = Date().startOfToday
let end = Date()


import SwiftUI

struct TodayInsightsView: View {
    let filter: DeviceActivityFilter
    @StateObject private var vm: UsageViewModel

    init(filter: DeviceActivityFilter) {
        self.filter = filter
        _vm = StateObject(wrappedValue: UsageViewModel(filter: filter))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if vm.isLoading {
                ProgressView("Loading Today’s Screen Time…")
            } else if let message = vm.errorMessage {
                Text(message)
                    .foregroundColor(.red)
            } else {
                Text("Today’s Screen Time")
                    .font(.title2).bold()

                Text(totalString(vm.totalTodaySeconds))
                    .font(.largeTitle).bold()

                Divider()

                Text("Top Apps")
                    .font(.headline)

                if vm.perAppToday.isEmpty {
                    Text("No usage recorded yet.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(vm.perAppToday.prefix(10), id: \.bundleIdentifier) { app in
                        HStack {
                            Text(app.displayName)
                            Spacer()
                            Text(totalString(app.seconds))
                                .monospacedDigit()
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .task {
            await vm.refreshToday()
        }
    }

    private func totalString(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds / 60)
        let hours = minutes / 60
        let remMins = minutes % 60
        if hours > 0 {
            return "\(hours)h \(remMins)m"
        } else {
            return "\(remMins)m"
        }
    }
    
    func requestScreenTimeAuthorizationIfNeeded() async {
        do {
            let status = AuthorizationCenter.shared.authorizationStatus
            if status != .approved {
                try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                let newStatus = AuthorizationCenter.shared.authorizationStatus
                if newStatus != .approved {
                    loggerNew.error("Screen Time authorization not approved. Status: \\ (String(describing: newStatus))")
//                    authErrorMessage = "Screen Time access not authorized."
//                    showingAuthError = true
                } else {
                    loggerNew.debug("Screen Time authorization approved.")
                }
            } else {
                loggerNew.debug("Screen Time authorization already approved.")
            }
        } catch {
            loggerNew.error("Failed to request Screen Time authorization: \\ (error.localizedDescription)")
//            authErrorMessage = "Failed to request Screen Time access."
//            showingAuthError = true
        }
    }
}

