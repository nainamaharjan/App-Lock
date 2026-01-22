//
//  DurationPickerView.swift
//  ScreenBreak
//
//  Created by Maharjan on 26/12/2025.
//

import SwiftUI

struct DurationPickerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var restrictionModel: RestrictionViewModel
    @Binding var isDurationPresented: Bool
    @Binding var restrictionDuration: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle()
                .frame(width: 30, height: 3, alignment: .center)
                .cornerRadius(5)
                .foregroundColor(.black.opacity(0.5))
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .padding(8)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
            Spacer()
            Text("Restriction Mode Duration Selection")
                .customFont(.headline)
                .fontWeight(.bold)
                .font(.body)
            Text("Please select your Restriction Mode Duration.")
                .customFont(.subheadline)
                .multilineTextAlignment(.center)
            Spacer()
            ZStack(alignment: .center) {
                Rectangle()
                    .foregroundColor(.gray.opacity(0.7))
                    .cornerRadius(10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                // Time Options: 15 mins, 30mins, 1 hour, 1 hour 30mins, 2 hours, 2.5 hours, 3 hours, End Of Day
                Picker("Select Your Restriction Time", selection: $restrictionDuration) {
                    ForEach(["2 mins","5 mins","15 mins","30 mins", "1 hour", "1 hour 30 mins", "2 hours", "2 hours 30 mins", "3 hours", "Rest Of Day"], id: \.self) { time in
                        Text("\(time)")
                    }
                }.pickerStyle(.wheel)
                    .padding(.all, 10)
                    .background(Color("backgroundColor"))

            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
            .frame(height: UIScreen.main.bounds.height * 0.25)
            Spacer()
            saveButton
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(EdgeInsets(top: 8, leading: 15, bottom: 20, trailing: 15))
        .background(Color("backgroundColor"))
        .interactiveDismissDisabled()
    }
    
    var saveButton: some View {
        Button(action: {
            isDurationPresented = false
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

func minutes(from selection: String, now: Date = Date()) -> Int? {
    let lower = selection.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

    // Special case: Rest Of Day — compute remaining minutes until midnight
    if lower == "rest of day" || lower == "end of day" {
        let calendar = Calendar.current
        if let startOfNextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) {
            let minutes = Int(startOfNextDay.timeIntervalSince(now) / 60)
            return max(0, minutes)
        }
        return nil
    }

    // Quick direct matches like "2 mins", "5 mins", "15 mins", "30 mins"
    if lower.hasSuffix("mins") || lower.hasSuffix("min") {
        if let number = Int(lower.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) {
            return number
        }
    }

    // Handle patterns like "1 hour", "2 hours", "1 hour 30 mins", "2 hours 30 mins"
    // Extract all numbers in order: [hours, minutes?]
    let numbers = lower
        .components(separatedBy: CharacterSet.decimalDigits.inverted)
        .compactMap { Int($0) }

    // Determine if the string contains hours/minutes keywords
    let hasHour = lower.contains("hour")
    let hasMin = lower.contains("min")

    var total = 0

    if hasHour && hasMin {
        // Expecting two numbers: hours, minutes (e.g., 1 hour 30 mins)
        if numbers.count >= 2 {
            total = numbers[0] * 60 + numbers[1]
            return total
        } else if numbers.count == 1 {
            // Fallback: only hours number found
            total = numbers[0] * 60
            return total
        }
    } else if hasHour {
        // Only hours (e.g., 1 hour, 2 hours)
        if let hours = numbers.first {
            return hours * 60
        }
    } else if hasMin {
        // Only minutes (e.g., 45 mins)
        if let mins = numbers.first {
            return mins
        }
    }

    // If nothing matched, return nil
    return nil
}
