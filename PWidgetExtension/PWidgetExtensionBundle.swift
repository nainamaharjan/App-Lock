//
//  PWidgetExtensionBundle.swift
//  PWidgetExtension
//
//  Created by Maharjan on 26/12/2025.
//

import WidgetKit
import SwiftUI

@main
struct PWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        PWidgetExtension()
        PWidgetExtensionControl()
        PWidgetExtensionLiveActivity()
    }
}
