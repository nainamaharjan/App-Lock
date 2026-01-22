//
//  CardView.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
import DeviceActivity
import ManagedSettings
import FamilyControls
import CoreHaptics

struct HapticFeedback: ViewModifier {
  private let generator: UIImpactFeedbackGenerator

  init(style: UIImpactFeedbackGenerator.FeedbackStyle) {
    generator = UIImpactFeedbackGenerator(style: style)
  }

  func body(content: Content) -> some View {
    content
      .onTapGesture(perform: generator.impactOccurred)
  }
}

extension View {
  func hapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle = .rigid) -> some View {
    self.modifier(HapticFeedback(style: style))
  }
}

extension Color{
    static let borderColor = Color("border")
}

struct CardView: View {
    let app: AppDeviceActivity
    let disablePopover:Bool
    
    @State private var tapped = false
    @State private var showInfo = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .fill(.clear)
                .shadow(radius: 10)
                .shadow(radius: 10)
            
            VStack {
                Label(app.token)
                    .labelStyle(.iconOnly)
                    .frame(width:50, height:50)
                    .scaleEffect(3)
                    .padding(4)
                    .mask(RoundedRectangle(cornerRadius: 8, style:.continuous))
                    .shadow(color:Color("shadowColor").opacity(0.7), radius:5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style:.continuous)
                            .stroke(Color.borderColor, lineWidth: 2)
                       )
                    
                    
                Text(app.displayName)
                    .font(.caption)
                    .lineLimit(1)
                    
            }
            .padding()
            .multilineTextAlignment(.center)
            
        }
        .frame(width: 90, height:60)
        .padding()
        .scaleEffect(tapped ? 1.4 : 1)
        .animation(.spring(response: 0.4, dampingFraction: 0.6))
        .onTapGesture{
            var temp = UIImpactFeedbackGenerator(style:.heavy)
            temp.impactOccurred()
            if !disablePopover{
                tapped.toggle()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    tapped.toggle()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3){
                    showInfo.toggle()
                }
            }
        }
        .sheet(isPresented: $showInfo) {
              CardViewPopup(app: app)
                  .presentationDetents([.height(250)])
                  .padding(.horizontal)
          }
    }
}

struct CardViewPopup: View {
    let app: AppDeviceActivity

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack(alignment: .center, spacing: 12) {
                Label(app.token)
                    .labelStyle(.iconOnly)
                    .frame(width: 56, height: 56)
                    .scaleEffect(3)
                    .padding(6)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.borderColor.opacity(0.6), lineWidth: 1)
                    )
                    .shadow(color: Color("shadowColor").opacity(0.2), radius: 6, y: 2)

                VStack(alignment: .leading, spacing: 4) {
                    Text(app.displayName)
                        .font(.title3.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(app.category)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Divider()

            // Stats
            VStack(spacing: 10) {
                InfoRow(title: "Screen Time", value: app.duration, systemImage: "clock")
                Divider()
                InfoRow(title: "Total Pickups", value: String(app.numberOfPickups), systemImage: "hand.tap")
                Divider()
                InfoRow(title: "Notifications", value: String(app.numberOfNotifs), systemImage: "bell")
            }
        }
        .frame(minWidth: 240, maxWidth: UIScreen.main.bounds.width)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.borderColor.opacity(0.7), lineWidth: 1)
        )
        .shadow(color: Color("shadowColor").opacity(0.15), radius: 12, y: 4)
        .padding(.horizontal)
    }
}
// MARK: - Reusable Row
private struct InfoRow: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 20)

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
        }
        .contentShape(Rectangle())
    }
}

