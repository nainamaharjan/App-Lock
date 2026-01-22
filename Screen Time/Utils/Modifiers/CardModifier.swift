//
//  CardModifier.swift
//  Screen Time
//
//  Created by Maharjan on 17/01/2026.
//

import SwiftUI

struct CardModifier: ViewModifier {
    let color: Color
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: gc.cornerRadius))
    }
}

extension View {
    func cardStyle( color: Color) -> some View {
        self.modifier(CardModifier(color: color))
    }
}
