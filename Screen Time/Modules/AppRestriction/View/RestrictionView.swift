//
//  RestrictionView.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
import WidgetKit

struct RestrictionView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isDiscouragedPresented = false
    @State private var isDurationPresented = false
    @State private var showToast = false
    @State private var toastMessage: String = "Session Added"
    @State private var isErrorToast: Bool = false
    @State private var sessionTitle: String = ""
    @ObservedObject var viewModel: RestrictionViewModel
    @EnvironmentObject var model: MyModel
    
    @State private var isBlockMode: Bool = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]
    @State private var restrictionDuration = "2 mins"
    @State private var noAppsAlert = false
    @State private var maxAppsAlert = false
    
    
    var body: some View {
        VStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .padding(8)
                        .background(Color.white.opacity(0.9))
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView {
                VStack(alignment: .leading) {
                    VStack(alignment: .center) {
                        Text("Create Session").customFont(.headline)
                            .padding(.vertical)
                        Spacer(minLength: 50)
                        Button {
                            isDurationPresented = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "clock")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                    .frame(width: 24, height: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Duration")
                                        .font(.subheadline).bold()
                                        .foregroundColor(.primary)
                                    Text(restrictionDuration)
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                        }
                        .buttonStyle(.plain)
                        
                        // App selection row
                        Button {
                            isDiscouragedPresented = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.fill")
                                    .font(.headline)
                                    .foregroundColor(.purple)
                                    .frame(width: 24, height: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("App Selection")
                                        .font(.subheadline).bold()
                                        .foregroundColor(.primary)
                                    Text("Choose apps to block")
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                        }
                        .buttonStyle(.plain)
                        Spacer(minLength: 50)
                        titleForm
                        selectedAppList
                        Toggle(isOn: Binding<Bool>(
                            get: { isBlockMode },
                            set: { newValue in
                                isBlockMode = newValue
                            }
                        )) {
                            Text("Block Mode")
                                .font(.headline).bold()
                                .foregroundColor(.black)
                        }
                        .padding(12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(isBlockMode ? .blue.opacity(0.2) : .gray.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                        Spacer(minLength: 50)
                        restrictionButton
                    }.padding()
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaPadding()
        .background(Color("backgroundColor"))
        .interactiveDismissDisabled()
        .sheet(isPresented: $isDiscouragedPresented) {
            FamilyPickerView(model: model, isDiscouragedPresented: $isDiscouragedPresented)
        }
        .sheet(isPresented: $isDurationPresented) {
            DurationPickerView(restrictionModel: viewModel, isDurationPresented: $isDurationPresented, restrictionDuration: $restrictionDuration)
                .presentationDetents([.medium])
        }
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
                        .background((isErrorToast ? Color.red : Color.black).opacity(0.9))
                        .clipShape(Capsule())
                        .shadow(radius: 6)
                        .padding(.bottom, 24)
                        Spacer()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        )
    }
    
    var titleForm: some View {
        VStack {
            // Label + smaller placeholder text field
            VStack(alignment: .leading, spacing: 6) {
                Text("Session Name")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                TextField("", text: $sessionTitle, prompt: Text("Enter session name").font(.caption))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.black.opacity(0.08), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
            }
            .padding(.bottom, 8)
        }
    }
    
    var restrictionButton: some View {
        Button(action: {
            // Validate session name
            if sessionTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                toastMessage = "Please enter a session name"
                isErrorToast = true
                withAnimation { showToast = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation { showToast = false }
                    isErrorToast = false
                }
                return
            }
            if model.selectionToDiscourage.applicationTokens.isEmpty {
                toastMessage = "Select at least one app to proceed"
                isErrorToast = true
                withAnimation { showToast = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation { showToast = false }
                    isErrorToast = false
                }
                return
            }
            viewModel.addSession(selectionToEncourage: model.selectionToDiscourage, title: sessionTitle, isBlockModel: isBlockMode, duration: minutes(from: restrictionDuration) ?? 0)
            viewModel.getAllSessions()
            toastMessage = "Session Added"
            isErrorToast = false
            withAnimation {
                showToast = true
            }
            // Auto-hide toast and dismiss after a brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation {
                    showToast = false
                }
                dismiss()
            }
        }) {
            Text("Add Session")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    var selectedAppList: some View {
        Group {
            if(MyModel.shared.selectionToDiscourage.applicationTokens.count > 0 ){
                VStack {
                    Text("Apps Selected").customFont(.headline)
                    ScrollView(.vertical) {
                        LazyVGrid(columns:columns, spacing: 10) {
                            ForEach(Array(MyModel.shared.selectionToDiscourage.applicationTokens), id: \.self) { app in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 25, style: .continuous)
                                        .fill(.clear)
                                        .shadow(radius: 10)
                                        .shadow(radius: 10)
                                    VStack {
                                        Label(app)
                                            .labelStyle(.iconOnly)
                                            .shadow(radius: 2)
                                            .scaleEffect(3)
                                            .frame(width:50, height:50)
                                        
                                    }
                                    .padding()
                                    .multilineTextAlignment(.center)
                                }
                                .frame(width: 100, height:100)
                                .padding()
                            }
                            ForEach(Array(MyModel.shared.selectionToDiscourage.categoryTokens), id: \.self) { app in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 25, style: .continuous)
                                        .fill(.clear)
                                        .shadow(radius: 10)
                                        .shadow(radius: 10)
                                    VStack {
                                        Label(app)
                                            .labelStyle(.iconOnly)
                                            .shadow(radius: 2)
                                            .scaleEffect(3)
                                            .frame(width:50, height:50)
                                        
                                    }
                                    .padding()
                                    .multilineTextAlignment(.center)
                                }
                                .frame(width: 100, height:100)
                                .padding()
                            }
                        }.padding()
                    }
                }.frame(width: UIScreen.main.bounds.width * 0.8)
                    .frame(maxHeight: 300)
            }
        }
    }
    
    func setTime(hour: Int, minute: Int) {
        let endTime = getEndTime(hourDuration: hour, minuteDuration: minute)
        UserDefaults.standard.set(endTime[0], forKey: "endHour")
        UserDefaults.standard.set(endTime[1], forKey: "endMins")
    }
    
    func startRestriction() {
        if(MyModel.shared.selectionToDiscourage.applicationTokens.count == 0 && MyModel.shared.selectionToDiscourage.categoryTokens.count == 0) {
            noAppsAlert = true
            maxAppsAlert = false
        } else if(MyModel.shared.selectionToDiscourage.applicationTokens.count >= 20) {
            noAppsAlert = false
            maxAppsAlert = true
        } else {
            noAppsAlert = false
            maxAppsAlert = false
            UserDefaults.standard.set(true, forKey: "inRestrictionMode")
            UserDefaults(suiteName:"group.com.parent.Screen-Time")!.set(true, forKey:"widgetInRestrictionMode")
            print("APPS SELECTED : \(MyModel.shared.selectionToDiscourage.applications.count)")
            for i in MyModel.shared.selectionToDiscourage.applications {
                print(i)
                MyModel.shared.addApp(name:i.localizedDisplayName ?? "Temp")
            }
            
            //UserDefaults.standard.set(MyModel.shared.selectionToDiscourage.categoryTokens, forKey: "lockedCategorie")
            let hourComponents = Calendar.current.dateComponents([.hour], from: Date())
            let curHour = hourComponents.hour ?? 0
            
            let minuteComponents = Calendar.current.dateComponents([.minute], from: Date())
            let curMins = minuteComponents.minute ?? 0
            
            self.viewModel.startMin = curMins
            self.viewModel.startHour = curHour
            
            switch restrictionDuration {
            case "2 mins":
                setTime(hour: 0, minute: 2)
            case "5 mins":
                setTime(hour: 0, minute: 5)
            case "15 mins":
                setTime(hour: 0, minute: 15)
            case "30 mins":
                setTime(hour: 0, minute: 30)
            case "1 hour":
                setTime(hour: 1, minute: 0)
            case "1 hour 30 mins":
                setTime(hour: 1, minute: 30)
            case "2 hours":
                setTime(hour: 2, minute: 0)
            case "2 hours 30 mins":
                setTime(hour: 2, minute: 30)
            case "3 hours":
                setTime(hour: 3, minute: 0)
            case "Rest of Day":
                UserDefaults.standard.set(23, forKey: "endHour")
                UserDefaults.standard.set(59, forKey: "endMins")
            default:
                print("Have you done something new?")
            }
            WidgetCenter.shared.reloadAllTimelines()
            MySchedule.setSchedule(endHour: UserDefaults.standard.integer(forKey: "endHour"), endMins: UserDefaults.standard.integer(forKey: "endMins"))
            dismiss()
        }
    }
}

func getEndTime(hourDuration: Int, minuteDuration: Int) -> [Int] {
    let hourComponents = Calendar.current.dateComponents([.hour], from: Date())
    let curHour = hourComponents.hour ?? 0
    
    let minuteComponents = Calendar.current.dateComponents([.minute], from: Date())
    let curMins = minuteComponents.minute ?? 0
    
    var endMins = minuteDuration + curMins
    var endHour = hourDuration + curHour
    
    if(endMins >= 60) {
        endMins -= 60
        endHour += 1
    }
    
    if(endHour > 23) {
        endHour = 23
        endMins = 59
    }
        
    return [endHour, endMins]
}

#Preview {
    RestrictionView(viewModel: RestrictionViewModel())
}

//func getRestrictionTime() -> Date{
//    switch restrictionDuration {
//    case "2 mins":
//        setTime(hour: 0, minute: 2)
//    case "5 mins":
//        setTime(hour: 0, minute: 5)
//    case "15 mins":
//        setTime(hour: 0, minute: 15)
//    case "30 mins":
//        setTime(hour: 0, minute: 30)
//    case "1 hour":
//        setTime(hour: 1, minute: 0)
//    case "1 hour 30 mins":
//        setTime(hour: 1, minute: 30)
//    case "2 hours":
//        setTime(hour: 2, minute: 0)
//    case "2 hours 30 mins":
//        setTime(hour: 2, minute: 30)
//    case "3 hours":
//        setTime(hour: 3, minute: 0)
//    case "Rest of Day":
//        UserDefaults.standard.set(23, forKey: "endHour")
//        UserDefaults.standard.set(59, forKey: "endMins")
//    default:
//        print("Have you done something new?")
//    }
//}

