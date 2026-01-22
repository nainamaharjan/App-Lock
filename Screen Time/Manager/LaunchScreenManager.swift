//
//  Untitled.swift
//  Screen Time
//
//  Created by Maharjan on 07/01/2026.
//

import Foundation

enum LaunchScreenPhase {
    case first
    case second
    case completed
}

final class LaunchScreenManager: ObservableObject {
    @Published private(set) var state: LaunchScreenPhase = .first
    func dismiss() {
        self.state = .second
        DispatchQueue.main.asyncAfter(deadline: .now() + 1){
            self.state = .completed
        }
    }
}
