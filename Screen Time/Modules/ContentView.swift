//
//  ContentView.swift
//  Screen Time
//
//  Created by Maharjan on 07/01/2026.
//

import SwiftUI
import CoreData
import FamilyControls
import ManagedSettings


struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("selectedTab") var selectedTab: Tab = .home
    @AppStorage("showOnboarding") var showOnboarding = true
    @AppStorage("firstTime") var firstTime = true
    @EnvironmentObject var launchScreenManager: LaunchScreenManager
    @State private var isPressed = false
    @State private var isPresentingPicker = false
    @State private var selection = FamilyActivitySelection()

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(Tab.home)

            AppRestrictionView()
                .tabItem {
                    Label("Focus", systemImage: "timer")
                }
                .tag(Tab.timer)
        }
        .familyActivityPicker(isPresented: $isPresentingPicker, selection: $selection)
        .background(Color("backgroundColor"))
//        .fullScreenCover(isPresented:$showOnboarding){
////            OnboardingView()
//        }
        .onAppear{
            Task {
                await requestScreenTimeAuthorizationIfNeeded()
            }
//            if !showOnboarding{
//                DispatchQueue
//                    .main
//                    .asyncAfter(deadline:.now() + 5){
//                        launchScreenManager.dismiss()
//                    }
//            }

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
