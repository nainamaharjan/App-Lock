//
//  TopAppView.swift
//  Screen Time
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI

struct AppUsage: Identifiable {
    let id = UUID()
    let displayName: String
    let duration: TimeInterval
}

struct TopAppsView: View {

    let apps: [AppUsage]

    private func format(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds / 60)
        let hours = minutes / 60
        let rem = minutes % 60
        return hours > 0 ? "\(hours)h \(rem)m" : "\(rem)m"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Apps").font(.headline)
            if apps.isEmpty {
                Text("No usage recorded").foregroundColor(.secondary)
            } else {
                ForEach(apps.prefix(10)) { app in
                    HStack {
                        Text(app.displayName)
                        Spacer()
                        Text(format(app.duration))
                            .monospacedDigit()
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
    }
}

#Preview {
    TopAppsView(apps: [
        .init(displayName: "Messages", duration: 3200),
        .init(displayName: "Safari", duration: 2600)
    ])
}
