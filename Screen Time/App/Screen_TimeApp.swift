//
//  Screen_Time.swift
//  Screen Time
//
//  Created by Maharjan on 26/12/2025.
//
//

import SwiftUI
import DeviceActivity
import FamilyControls
import ManagedSettings

@main
struct Screen_TimeApp: App {
    
    let persistenceController = PersistenceController.shared
    let center = AuthorizationCenter.shared
    @StateObject var launchScreenManager = LaunchScreenManager()
    @StateObject var model = MyModel.shared
    @StateObject var store = ManagedSettingsStore()
    @State var show = false
    
    var body: some Scene {
        WindowGroup {
            VStack {
                ContentView().environmentObject(model)
                    .environmentObject(store)
            }
            .environmentObject(launchScreenManager)
            .onAppear{
                Task{
                    do{
                        try await center.requestAuthorization(for: FamilyControlsMember.individual)
                        show = true
//                            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
//                                if success {
//                                    print("All set!")
//                                } else if let error = error {
//                                    print(error.localizedDescription)
//                                }
//                            }
                        
                    }catch{
                        //Handle error here
                    }
                }
            }

        }
    }
}
