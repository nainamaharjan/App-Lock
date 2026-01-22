//
//  TabBar.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
//import RiveRuntime
//
//struct TabBar: View {
//    @AppStorage("selectedTab") var selectedTab: Tab = .home
//    let icon = RiveViewModel(fileName: "icons", stateMachineName: "CHAT_Interactivity", artboardName: "CHAT")
//    var body: some View {
//        VStack{
//            Spacer()
//            HStack{
//                ForEach(tabItems){ item in
//                    Button{
//                        try? item.icon.setInput("active", value: true)
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 1){
//                            try? item.icon.setInput("active", value: false)
//                        }
//                        withAnimation{
//                            selectedTab = item.tab
//                        }
//                    } label: {
//                        item.icon.view()
//                            .frame(height:36)
//                            .opacity(selectedTab == item.tab ? 1: 0.5)
//                            .background(
//                                VStack{
//                                    RoundedRectangle(cornerRadius: 2)
//                                        .frame(width: selectedTab == item.tab ? 20: 0, height: 4)
//                                        .offset(y: -4)
//                                        .opacity(selectedTab == item.tab ? 1:0)
//                                    Spacer()
//                                }
//                            )
//                            
//                    }
//                }
//            }
//            .padding(12)
//            .background(Color("Background 2").opacity(0.8))
//            .background(.ultraThinMaterial)
//            .mask(RoundedRectangle(cornerRadius: 24, style: .continuous))
//            .shadow(color: Color("Background 2").opacity(0.3), radius: 20, x: 0, y: 20)
//            .overlay(
//                RoundedRectangle(cornerRadius: 24,style: .continuous)
//                    .stroke(
//                        .linearGradient(colors:[.white.opacity(0.5), .white.opacity(0.4)],
//                                        startPoint: .topLeading,
//                                        endPoint:.bottomTrailing)
//                           )
//            )
//            .padding(.horizontal, 24)
//            
//        }
//    }
//}
//
//struct TabBar_Previews: PreviewProvider {
//    static var previews: some View {
//        HomeView()
//    }
//}

enum Tab: String{
    case home
//    case star
    case timer
//    case search
}
