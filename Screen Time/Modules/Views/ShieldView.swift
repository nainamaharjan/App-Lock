//
//  ShieldView.swift
//  Screen Time
//
//  Created by Maharjan on 26/12/2025.
//
//

import SwiftUI
import os.log
import ManagedSettings
import SwiftUICharts
import DeviceActivity
import FamilyControls



private let logger = Logger(subsystemName: "ShieldView", category: "View")
let loggerNew = Logger(subsystemName: "TodayInsightsView", category: "View")

struct ShieldView: View {
    @EnvironmentObject private var manager: ShieldViewModel
    @State private var showActivityPicker = false
    
    let store = ManagedSettingsStore.shared
    
    @State private var filter = DeviceActivityFilter(
        segment: .daily(
            during: Calendar.current.dateInterval(
               of: .day, for: .now
            )!
        ),
        users: .all,
        devices: .init([.iPhone, .iPad])
    )
    @State private var showingAuthError = false
    @State private var authErrorMessage: String? = nil
    
    @State private var showingTimePicker = false
    @State private var selectedHours: Int = 0
    @State private var selectedMinutes: Int = 0
    
    @State private var homeContext: DeviceActivityReport.Context = .init(rawValue: "Total Activity")
    @State private var topAppsContext: DeviceActivityReport.Context = .init(rawValue: "Top Apps")
    @State private var totalActivityContext: DeviceActivityReport.Context = .init(rawValue: "Total Activity Report")
    @State private var pickupsContext: DeviceActivityReport.Context = .init(rawValue: "Total Pickups Report")

    enum ReportKind: String, CaseIterable, Identifiable {
        case home = "Home"
        case topApps = "Top Apps"
        case totalActivity = "Total Activity"
        case pickups = "Pickups"
        var id: String { rawValue }
    }
    @State private var selectedReport: ReportKind = .home
    
    var body: some View {
            VStack {
                Picker("Report", selection: $selectedReport) {
                    ForEach(ReportKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }
                .pickerStyle(.segmented)

                // Render selected report from the extension
                Group {
                    switch selectedReport {
                    case .home:
                        DeviceActivityReport(homeContext, filter: filter)
                    case .topApps:
                        DeviceActivityReport(topAppsContext, filter: filter)
                    case .totalActivity:
                        DeviceActivityReport(totalActivityContext, filter: filter)
                    case .pickups:
                        DeviceActivityReport(pickupsContext, filter: filter)
                    }
                }
                .frame(maxWidth: .infinity)
                Spacer()
                selectButton
                timeButton
                lockButton
                         }
            .onAppear {
                Task {
                    await requestScreenTimeAuthorizationIfNeeded()
                    await scheduleMonitoringForReports()
                }
            }
            
//        .toolbar {
//            ToolbarItem(placement: .topBarTrailing) {
//                lockButton
//            }
//        }
        .familyActivityPicker(
            isPresented: $showActivityPicker,
            selection: $manager.familyActivitySelection
        )
        .sheet(isPresented: $showingTimePicker) {
            VStack(spacing: 16) {
                Text("Select Duration")
                    .font(.title3).bold()
                HStack {
                    if selectedHours != 0 {Text("\(selectedHours)hr").font(.title2).bold()}
                    if selectedMinutes != 0 {Text("\(selectedMinutes)min").font(.title2).bold()}
                }
                HStack(spacing: 24) {
                    VStack {
                        Text("Hour")
                            .font(.title3)
                        Picker("Hours", selection: $selectedHours) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text("\(hour)").tag(hour)
                                    .font(.title)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: .infinity)
                    }
                    .frame(height: 200)

                    VStack {
                        Text("Minute")
                            .font(.title3)
                        Picker("Minutes", selection: $selectedMinutes) {
                            ForEach(0..<60, id: \.self) { minute in
                                Text("\(minute)").tag(minute)
                                    .font(.title)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: .infinity)
                    }.frame(height: 200)
                }
                .frame(height: 230)
                Spacer()
                HStack {
                    Button(role: .cancel) { showingTimePicker = false } label: {
                        Text("Cancel")
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        // Confirm selection and dismiss
                        showingTimePicker = false
                    } label: {
                        Text("Done")
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .task {
            await scheduleMonitoringForReports()
        }
        .alert("Screen Time Access", isPresented: $showingAuthError, actions: {
            Button("OK", role: .cancel) { }
        }, message: {
            Text(authErrorMessage ?? "An unknown error occurred.")
        })
    }
    
}

// MARK: Views
private extension ShieldView {
    var selectButton: some View {
        HStack {
            Button(action: onPressSelect) {
                Label("Select apps to lock", systemImage: "gearshape.fill")
                    .font(.headline)
                    .bold()
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .foregroundStyle(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.blue)
                            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
                    )
            }
        
        }
        .padding(.horizontal)
    }
    
    var timeButton: some View {
        HStack {
            Button(action: { showingTimePicker = true }) {
                let labelText: String = {
                    if selectedHours == 0 && selectedMinutes == 0 { return "Select time" }
                    let h = selectedHours
                    let m = selectedMinutes
                    let hPart = h > 0 ? "\(h) hr" + (h == 1 ? "" : "s") : nil
                    let mPart = m > 0 ? "\(m) min" + (m == 1 ? "" : "s") : nil
                    return [hPart, mPart].compactMap { $0 }.joined(separator: " ")
                }()
                Label(labelText, systemImage: "clock")
                    .font(.headline)
                    .bold()
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .foregroundStyle(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.blue)
                            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
                    )
            }
        }
        .padding(.horizontal)
    }
    
    var lockButton: some View {
        HStack {
            Button(action: onLock) {
                Label(UserDefaultHelper.shared.isLocked ? "Unlock" : "Lock", systemImage: UserDefaultHelper.shared.isLocked ?  "lock.open.fill" : "lock.fill" )
                    .font(.headline)
                    .bold()
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .foregroundStyle(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.blue)
                            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
                    )
            }
        
        }
        .padding(.horizontal)
    }
    
//    var lockButton: some View {
//        Button(action: onLock) {
//            Label("Select apps to lock", systemImage: "lock.fill")
//                .font(.headline)
//                .frame(maxWidth: .infinity)
//                .frame(height: 50)
//                .foregroundStyle(.white)
//                .background(Color.blue)
//                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
////            Image(systemName: "lock.fill")
//        }
//    }
}

// MARK: Internals
private extension ShieldView {
    func scheduleMonitoringForReports() async {
        // Ensure Screen Time authorization is granted before scheduling
        let status = AuthorizationCenter.shared.authorizationStatus
        guard status == .approved else { return }
        let center = DeviceActivityCenter()
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        do {
            try await center.startMonitoring(DeviceActivityName("Home Report"), during: schedule)
        } catch {
            logger.error("Failed to start monitoring Home Report: \(error.localizedDescription)")
        }
        do {
            try await center.startMonitoring(DeviceActivityName("Top Apps"), during: schedule)
        } catch {
            logger.error("Failed to start monitoring Top Apps Report: \(error.localizedDescription)")
        }
        do {
            try await center.startMonitoring(DeviceActivityName("Total Activity Report"), during: schedule)
        } catch {
            logger.error("Failed to start monitoring Total Activity Report: \(error.localizedDescription)")
        }
        do {
            try await center.startMonitoring(DeviceActivityName("Total Pickups Report"), during: schedule)
        } catch {
            logger.error("Failed to start monitoring Total Pickups Report: \(error.localizedDescription)")
        }
    }

    func requestScreenTimeAuthorizationIfNeeded() async {
        do {
            let status = AuthorizationCenter.shared.authorizationStatus
            if status != .approved {
                try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                let newStatus = AuthorizationCenter.shared.authorizationStatus
                if newStatus != .approved {
                    logger.error("Screen Time authorization not approved. Status: \(String(describing: newStatus))")
                    authErrorMessage = "Screen Time access not authorized."
                    showingAuthError = true
                } else {
                    logger.debug("Screen Time authorization approved.")
                }
            } else {
                logger.debug("Screen Time authorization already approved.")
            }
        } catch {
            logger.error("Failed to request Screen Time authorization: \(error.localizedDescription)")
            authErrorMessage = "Failed to request Screen Time access."
            showingAuthError = true
        }
    }

    func onPressSelect() {
        logger.debug("Configuration button pressed.")
        showActivityPicker = true
    }
    
    func onLock() {
        logger.debug("Apply settings button pressed.")
        UserDefaultHelper.shared.isLocked = !UserDefaultHelper.shared.isLocked
        manager.isShieldEnabled = UserDefaultHelper.shared.isLocked
        manager.toggleShield()
        UserDefaultHelper.shared.selectedHours = selectedHours
        UserDefaultHelper.shared.selectedMinutes = selectedMinutes
    }
}

#Preview {
    NavigationStack {
        ShieldView()
    }
    .environmentObject(ShieldViewModel())
}

