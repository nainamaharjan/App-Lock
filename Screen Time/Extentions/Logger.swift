//
//  Logger.swift
//  Screen Time
//
//  Created by Maharjan on 26/12/2025.
//
//

import Foundation
import os.log

extension Logger {
    init(subsystemName: String, category: String) {
        guard let bundleIdentifier = Bundle.main.bundleIdentifier else {
            fatalError("Unable to retrieve bundle identifier.")
        }
        
        self.init(subsystem: bundleIdentifier + ".\(subsystemName)", category: category)
    }
}

