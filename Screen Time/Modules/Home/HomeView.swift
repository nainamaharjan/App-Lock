//
//  HomeView.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
import SwiftUICharts
//import RiveRuntime
import DeviceActivity

struct HomeView: View {
    
    @State private var homeContext: DeviceActivityReport.Context = .init(rawValue: "Home Report")
    @State private var filter = DeviceActivityFilter(
        segment: .daily(
            during: Calendar.current.dateInterval(
               of: .day, for: .now
            )!
        ),
        users: .all,
        devices: .init([.iPhone, .iPad])
    )
    @State private var isReportVisible = false
    @State private var reportID = UUID()
    
    @EnvironmentObject var model: MyModel
    
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.font : UIFont(name: "Poppins-Bold", size: 40)!]

        }
    

    var body: some View {
        NavigationView {
            VStack{
                ScrollView(showsIndicators: false) {
                        Group {
                            if isReportVisible {
                                DeviceActivityReport(homeContext, filter: filter)
                                    .id(reportID)
                                    .frame(height: UIScreen.main.bounds.height - 250)
                            } else {
                                ProgressView()
                                    .frame(maxWidth: .infinity, minHeight: 120)
                            }
                        }
                }
            }
            .safeAreaPadding()
            .navigationTitle("Home")
            .frame(maxWidth: .infinity)
            .background(Color("backgroundColor"))
            .onAppear {
                DispatchQueue.main.async {
                    isReportVisible = true
                }
            }
            .onDisappear {
                isReportVisible = false
            }
        }
        .navigationViewStyle(.stack)
        
    }

}



struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
