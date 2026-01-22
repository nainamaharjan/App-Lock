//
//  FamilyPickerView.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
import FamilyControls

struct FamilyPickerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var model: MyModel
    @Binding var isDiscouragedPresented: Bool

    @State private var noAppsAlert = false
    @State private var maxAppsAlert = false
    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            Rectangle()
                .frame(width: 30, height: 3, alignment: .center)
                .cornerRadius(5)
                .foregroundColor(.black.opacity(0.5))
            Spacer(minLength: 10)
            HStack{
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .padding(8)
                        .background(Color.white.opacity(0.9))
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
                }
                .safeAreaPadding()
                .buttonStyle(.plain)
                .accessibilityLabel("Close")
                Spacer()
            }
            Spacer()
            Text("App Selection")
                .customFont(.title)
                .fontWeight(.bold)
                .foregroundColor(.black)
                .font(.body)
            Spacer()
            Text("Select apps to lock during Restriction Mode.")
                .customFont(.headline)
                .multilineTextAlignment(.center)
                .foregroundColor(.gray.opacity(0.4))
            Spacer()
            ZStack(alignment: .center) {
                Rectangle()
                    .cornerRadius(10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                FamilyActivityPicker(selection: $model.selectionToDiscourage)
                    .padding(.all, 10)
                    
            }
            
            
            Spacer()
            saveButton
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(EdgeInsets(top: 8, leading: 15, bottom: 20, trailing: 15))
        .foregroundColor(.white)
        .alert(isPresented: $noAppsAlert) {
            Alert(
                title: Text("No Apps Selected"),
                message: Text("Please select at least 1 app.")
            )
        }
    }
    
    var saveButton: some View {
        Button(action: {
            if(MyModel.shared.selectionToDiscourage.applicationTokens.count == 0 && MyModel.shared.selectionToDiscourage.categoryTokens.count == 0) {
                noAppsAlert = true
            } else {
                isDiscouragedPresented = false
            }
        }) {
            Text("Confirm")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
