//
//  HomeReportView.swift
//  ReportExtension
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI
import SwiftUICharts
import DeviceActivity
import Charts

struct HomeReportView: View {
    
    var homeReport: ChartAndTopThreeReport
    private let fixedColumns =  [GridItem(.fixed(80)), GridItem(.fixed(80)), GridItem(.fixed(80)), GridItem(.fixed(80))]
    
    var body: some View {
        VStack(spacing: 20){
            Spacer(minLength:40)
            Text("Screen Time Today")
                .font(.title2).bold()
            Text("\(homeReport.totalDuration.formatedDuration())")
                .font(.title).bold()
            Spacer(minLength:20)
            topAppList
            topCategory
        }
    }
    
    var topAppList: some View{
        VStack(alignment:.leading){
            Text("Top Apps Today")
                .font(.title2).bold()
            
            Rectangle()
                .fill(Color("border"))
                .frame(width:150, height: 3)
                .edgesIgnoringSafeArea(.horizontal)
            
            LazyVGrid(columns:fixedColumns, spacing:2){
                ForEach(homeReport.topApps.prefix(4)){ app in
                    CardView(app:app, disablePopover: false)
                }
            }
        }
        .padding()

    }
    
    var topCategory: some View{
        VStack(alignment:.leading){
            Text("Top Category")
                .font(.title2).bold()
            
            Rectangle()
                .fill(Color("border"))
                .frame(width:150, height: 3)
                .edgesIgnoringSafeArea(.horizontal)
            
            LazyVStack(alignment: .leading, spacing: 8) {
                ForEach(homeReport.categoryChartData.prefix(4), id: \.0) { item in
                    HStack {
                        Text(item.0)
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.0f min", item.1))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    Divider()
                }
            }
        }
        .padding()

    }
}


