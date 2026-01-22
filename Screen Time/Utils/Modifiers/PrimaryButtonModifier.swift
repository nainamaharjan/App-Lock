//
//  PrimaryButtonModifier.swift
//  Screen Time
//
//  Created by Maharjan on 17/01/2026.
//

import SwiftUI

struct PrimaryButtonModifier: ViewModifier {
    let color: Color
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(color.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: gc.cornerRadius))
    }
}

extension View {
    func primaryButtonStyle( color: Color) -> some View {
        self.modifier(PrimaryButtonModifier(color: color))
    }
}
