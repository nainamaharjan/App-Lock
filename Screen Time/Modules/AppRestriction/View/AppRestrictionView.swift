//
//  AppRestrictionView.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
import UserNotifications
import ManagedSettings
import WidgetKit

struct AppRestrictionView: View {
    @ObservedObject var viewModel = RestrictionViewModel()
    @ObservedObject var model = MyModel.shared
    @State private var showingRestrictionView = false
    @State private var showHelp = false
    @State private var scale = 0.1
    @AppStorage("endHour") private var endHour = 0
    @AppStorage("endMins") private var endMins = 0
    @AppStorage("inRestrictionMode") private var inRestrictionMode = false
    @AppStorage("widgetEndHour", store: UserDefaults(suiteName:"group.com.parent.Screen-Time")) private var widgetEndHour = 0
    @AppStorage("widgetEndMins", store: UserDefaults(suiteName:"group.com.parent.Screen-Time")) private var widgetEndMins = 0
    @AppStorage("widgetInRestrictionMode", store: UserDefaults(suiteName:"group.com.parent.Screen-Time")) private var widgetInRestrictionMode = false
    
    @State private var showToast = false
    @State private var toastMessage: String = "Session Added"
    @State private var isErrorToast: Bool = false
    
    @State private var showBlockMode = false
    
    @State private var tokens: Set<ApplicationToken> = []
//    @State private var expirationTimer: Timer?
    
    private func refreshTokensFromStore() {
        let store = ManagedSettingsStore()
        tokens = store.shield.applications ?? []
    }
    
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.font : UIFont(name: "Poppins-Bold", size: 40)!]
        refreshTokensFromStore()
        viewModel.getAllSessions()
        }
    
    // Stable, sorted view of application tokens for use in ForEach
    private var tokenList: [ApplicationToken] {
        Array(tokens).sorted { (lhs: ApplicationToken, rhs: ApplicationToken) -> Bool in
            // ApplicationToken doesn't expose bundleIdentifier. Use a stable textual description.
            let l = String(describing: lhs)
            let r = String(describing: rhs)
            if l == r { return l < r }
            return l < r
        }
    }
    
    // Main View for Restrictions page
    var body: some View {
        NavigationView {
            ZStack {
                Color("backgroundColor").edgesIgnoringSafeArea(.all)
                ScrollView(showsIndicators: false) {
                    baseView
                        .blur(radius: showHelp ? 30: 0)
                }
                
                if showHelp{
                    tutorialRestrictions
                        .scaleEffect(scale)
                        .onAppear{
                            withAnimation(.easeInOut(duration: 0.3)) {
                                scale = 1.1
                            }
                        }
                }
                
            }
            .navigationTitle("Focus Mode")
            .background(Color("backgroundColor"))
            .sheet(isPresented: $showBlockMode) {
                BlockModeView(startTapped: {
                    self.enableShield(newValue: true, session: viewModel.selectedBlockModeSession!)
                    FocusSessionStore.shared.setEnabled(for: viewModel.selectedBlockModeSession!.id, to: true)

                    Task { @MainActor in
                        let success = await GuidedAccessManager.shared.requestSession(enabled: true)
                        print("Requested Guided Access session: \(success)")
                        // isEnabled will update shortly via the notification; avoid reading it immediately.
                    }
                }, session: viewModel.selectedBlockModeSession!)
            }
//            .sheet(isPresented: $showBlockMode) {
//                BlockModeView(startTapped: {
//                    self.enableShield(newValue: true, session: viewModel.selectedBlockModeSession!)
//                    FocusSessionStore.shared.setEnabled(for: viewModel.selectedBlockModeSession!.id, to: true)
//                    Task{
//                        await GuidedAccessManager.shared.requestSession(enabled: true)
//                        print("BlockMode: \(GuidedAccessManager.shared.isEnabled)")
//                    }
//                   
////                    UIAccessibility.requestGuidedAccessSession(enabled: true, completionHandler: {_ in
////                    print("After Enabling start")
////                    
////                        
////                    })
//                }, session: viewModel.selectedBlockModeSession!)
//            }
            .overlay(
                Group {
                    if showToast {
                        VStack {
                            HStack {
                                Image(systemName: isErrorToast ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                    .foregroundColor(.white)
                                Text(toastMessage)
                                    .foregroundColor(.white)
                                    .bold()
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .background((isErrorToast ? Color.red : Color.green).opacity(0.9))
                            .clipShape(Capsule())
                            .shadow(radius: 6)
                            .padding(.bottom, 24)
                            Spacer()
                        }
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
            )
            .onAppear(perform: {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
                    if success {
                        print("All set!")
                    } else if let error = error {
                        print(error.localizedDescription)
                    }
                }
            }).onDisappear(perform: {
                checkForRestrictionMode()
            })
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing){
                    Button(action: {
//                        MyModel.shared.deleteAllApps()
                        showHelp.toggle()
                        scale = 0.1
                    }) {
                        Image(systemName: "questionmark.circle")
                            .renderingMode(.original)
                    }
                }
                
            }
            .onChange(of: inRestrictionMode) { _, _ in
                refreshTokensFromStore()
            }
        }
        .navigationViewStyle(.stack)
    }
    
    var tutorialRestrictions: some View{
        ZStack{
            Color(.lightGray).opacity(0.7)
            VStack(alignment:.center){
                Text("Restriction mode enables you to designate which applications you wish to impose limitations upon, along with the precise duration of their restricted usage. Subsequently, shields will be deployed to enforce the set restrictions until the expiration of the designated time frame, at which point they will be lifted. Exercise discretion in your selection!")
                    .customFont(.subheadline)
                    .multilineTextAlignment(.center)
                Spacer()
                    .frame(height:30)
                Button{
                    showHelp.toggle()
                    scale = 0.1
                }label:{
                    Text("OK")
                        .customFont(.headline)
                        .foregroundColor(.blue.opacity(0.5))
                        
                }
                .frame(width:60, height: 30)
                .background(Color.white.opacity(0.6))
                .mask(RoundedRectangle(cornerRadius: 30))
                .shadow(radius:10)
            }
            .padding()
        }
        .frame(width:UIScreen.main.bounds.width * 0.8, height: UIScreen.main.bounds.height * 0.45)
        .mask(RoundedRectangle(cornerRadius:20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color("Border"), lineWidth: 2))
        
    }
    
    // Create view that will render when in restriction mode
    var restrictionView: some View{
        VStack() {
            Spacer()
            VStack {
                
                HStack {
                    Text("Your apps will unlock at").customFont(.subheadline)
                    Text("\(formatTime(hours: endHour, minutes: endMins))")
                        .customFont(.subheadline)
                }
            }
            Spacer()
            Text("Restricted Apps + Categories ").customFont(.title3)
            List {
                Section {
                    ForEach(tokenList, id: \.self) { (token: ApplicationToken) in
                        Label {
                            // ApplicationToken doesn't expose bundle identifiers; use a stable textual description instead.
                            Text(String(describing: token))
                                .customFont(.body)
                        } icon: {
                            Image(systemName: "app.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24, alignment: .center)
                                .foregroundStyle(.blue)
                        }
                    }
                    ForEach(Array(model.selectionToEncourage.categoryTokens), id: \.self) {token in
                        Label(token)
                    }
                }
                
            }.background(Color(.clear))
        }.padding()
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
//                for idx in sessions.indices {
//                    sessions[idx].isActive = false
//                }
                ManagedSettingsStore.shared.clearAllSettings()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "pause.circle.fill")
                        .foregroundColor(.orange)
                    Text("Deactivate All")
                        .font(.headline)
                        .foregroundColor(.black)
                    Spacer()
                }
                .cardStyle(color: .orange)
            }
            .buttonStyle(.plain)

            Button {
                FocusSessionStore.shared.clearAllSessions()
                viewModel.getAllSessions()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                    Text("Delete All Sessions")
                        .font(.headline)
                        .foregroundColor(.black)
                    Spacer()
                }
                .cardStyle(color: .red)
            }
            .buttonStyle(.plain)
        }
    }
    
    // Create view that will render when there are no current restrictions
    var baseView: some View{
        VStack(alignment: .center, spacing: 20) {
            Image(systemName: "hourglass.circle.fill")
                .font(.largeTitle)
                .foregroundColor(.blue)
            Text("Stay Focused").customFont(.title2).multilineTextAlignment(.center)
            HStack(spacing: 12) {
                statCard(label: "Soft Mode", icon: "timer", value: viewModel.getSoftModeCount(), color: .orange)
                statCard(label: "Block Mode", icon: "hand.raised.fill", value: viewModel.getBlockModeCount(), color: .blue)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            
                .sheet(isPresented: $showingRestrictionView) {
                RestrictionView(viewModel: viewModel)
            }
            sessionView
            addSession
            actionButtons
            Spacer(minLength: 100)
        }
        .padding()
    }
    
    func statCard(label: String, icon: String, value: Int, color: Color) -> some View {
        VStack {
            Label(label, systemImage: icon)
                .font(.headline)
                .foregroundColor(color)
            if value > 0 {
                Text("\(value)")
                    .font(.title2)
                    .bold()
                    .foregroundColor(color)
                    .padding(.top, 8)
            }
        }
        .cardStyle(color: color)
    }
    
    var sessionView: some View {
        VStack(alignment: .leading) {
            HStack(spacing: 12) {
                Text("Sessions").customFont(.subheadline).multilineTextAlignment(.leading).bold()
                    .foregroundColor(.gray.opacity(0.5))
            }
            
            VStack {
                if inRestrictionMode {
                    restrictionView
                        .blur(radius: showHelp ? 30: 0)
                } else if viewModel.allSessions.isEmpty {
                    VStack {
                        Image(systemName: "timer")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        Text("Sessions")
                            .customFont(.headline)
                            .foregroundColor(.gray.opacity(0.5))
                    }
                    .frame(height: 150)
                } else {
                    VStack(spacing: 12) {
                        ForEach(viewModel.allSessions.indices, id: \.self) { index in
                            let data = viewModel.allSessions[index]
                            SessionCardView(
                                session: data,
                                selectedSession: $viewModel.selectedBlockModeSession,
                                showBlockMode: {
                                    viewModel.selectedBlockModeSession = data
                                    showBlockMode = true
                                },
                                onEnableShield: { newValue, session in
                                    self.enableShield(newValue: newValue, session: session)
                                },
                                onShowToastEnabled: {
                                    self.showToastEnabled()
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    var addSession: some View {
        Button(action: { showingRestrictionView.toggle() }) {
            Label("Add Session", systemImage: "plus")
                .primaryButtonStyle( color: .blue)
        }
    }
    
    // Update Restriction Mode
    func checkForRestrictionMode() -> Void {
        let hourComponents = Calendar.current.dateComponents([.hour], from: Date())
        let curHour = hourComponents.hour ?? 0
        
        let minuteComponents = Calendar.current.dateComponents([.minute], from: Date())
        let curMins = minuteComponents.minute ?? 0

        if(curHour > endHour){
            widgetInRestrictionMode = false
            inRestrictionMode = false
            model.deleteAllApps()
            refreshTokensFromStore()
        } else if(curHour == endHour && curMins >= endMins){
            widgetInRestrictionMode = false
            inRestrictionMode = false
            model.deleteAllApps()
            refreshTokensFromStore()
        }
    }
    
    func enableShield(newValue: Bool, session: FocusSessionData) {
        FocusSessionStore.shared.setEnabled(for: session.id, to: newValue)
        UserDefaults.standard.set(newValue, forKey: "session_\(session.id)_isEnabled")
        if newValue {
            let twoMinutesLater = Date().addingTimeInterval(TimeInterval(session.timeLimitMinutes * 60))
            FocusSessionStore.shared.setLockedUpTo(for: session.id, to: twoMinutesLater)
        } else {
            FocusSessionStore.shared.setLockedUpTo(for: session.id, to: nil)
        }
        viewModel.getAllSessions()
        model.setShieldRestrictions(selection: session.selectionToEncourage, enable: newValue)
    }
    
    func showToastEnabled() {
        toastMessage = "Session Started"
        isErrorToast = false
        withAnimation { showToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { showToast = false }
            isErrorToast = false
        }
        return
    }
}

func formatTime(hours: Int, minutes: Int) -> String {
    var h = "\(hours)"
    var m = "\(minutes)"
    var pm = false
    if(hours % 12 > 0){
        h = "\(hours % 12)"
        pm = true
    }
    if(hours == 12){
        pm = true
    }
    if(minutes < 10){
        m = "0\(minutes)"
    }
    
    if(pm) {
        return "\(h):\(m) PM"
    } else {
        return "\(h):\(m) AM"
    }
}

#Preview {
    AppRestrictionView()
}

