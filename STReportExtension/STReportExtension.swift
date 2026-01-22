//
//  STReportExtension.swift
//  STReportExtension
//
//  Created by Maharjan on 26/12/2025.
//

//import DeviceActivity
//import ExtensionKit
//import SwiftUI
//
//@main
//struct STReportExtension: DeviceActivityReportExtension {
//    var body: some DeviceActivityReportScene {
//        TotalActivityReport { formatted in
//            TotalActivityView(totalActivity: formatted)
//        }
//        TopAppsSummaryReport { apps in
////            TopAppsView(apps: apps)
//            TopAppsSummaryView(text: apps)
//        }
////        PickupsReport { pickups in
////            PickupsView(pickups: pickups)
////        }
//    }
//}

import DeviceActivity
import ExtensionKit
import SwiftUI

@main
struct STReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        // Create a report for each DeviceActivityReport.Context that your app supports.
        HomeReport {chartAndTopThreeReport in
            HomeReportView(homeReport: chartAndTopThreeReport)
        }
        
        TopAppsReport {topThreeReport in
            TopThreeView(topThreeReport: topThreeReport)
        }
        
        TotalActivityReport { totalActivity in
            TotalActivityView(activityReport: totalActivity)
        }
        
        WidgetReport{ report in
            WidgetReportView(widgetReport: report)
        }
        
        TotalPickupsReport { moreInsightsReport in
            PickupsChartView(moreInsightsReport: moreInsightsReport)
        }
       
        

    }
    
   
}
