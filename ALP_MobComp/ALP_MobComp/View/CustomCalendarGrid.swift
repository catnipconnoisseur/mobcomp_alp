////
////  CustomCalendarGrid.swift
////  ALP_MobComp
////
////  Created by Stefanie Agahari on 11/12/25.
////
//
//import Foundation
//import SwiftUI
//
//struct CustomCalendarGrid: View {
//    @Binding var startDate: Date?
//    @Binding var endDate: Date?
//    let themeColor: Color
//    
//    @State private var currentMonthOffset = 0
//    let calendar = Calendar.current
//    let columns = Array(repeating: GridItem(.flexible()), count: 7)
//    
//    var body: some View {
//        VStack {
//            // Header Bulan
//            HStack {
//                Button(action: { currentMonthOffset -= 1 }) {
//                    Image(systemName: "chevron.left").foregroundColor(.black)
//                }
//                Spacer()
//                Text(monthTitle(offset: currentMonthOffset))
//                    .font(.headline)
//                Spacer()
//                Button(action: { currentMonthOffset += 1 }) {
//                    Image(systemName: "chevron.right").foregroundColor(.black)
//                }
//            }
//            .padding(.bottom)
//            
//            // Nama Hari
//            HStack {
//                ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
//                    Text(day).font(.caption).foregroundColor(.gray).frame(maxWidth: .infinity)
//                }
//            }
//            
//            // Grid Tanggal
//            LazyVGrid(columns: columns, spacing: 15) {
//                ForEach(daysInMonth(offset: currentMonthOffset), id: \.self) { date in
//                    if let date = date {
//                        DayCell(date: date)
//                    } else {
//                        Text("").frame(height: 35)
//                    }
//                }
//            }
//        }
//    }
//    
//    @ViewBuilder
//    func DayCell(date: Date) -> some View {
//        let isSelected = isDateSelected(date)
//        let inRange = isDateInRange(date)
//        
//        Text("\(calendar.component(.day, from: date))")
//            .font(.system(size: 14, weight: .medium))
//            .frame(width: 35, height: 35)
//            .background(
//                ZStack {
//                    // Logic visual range selection
//                    if inRange { Circle().fill(themeColor.opacity(0.2)) }
//                    if isSelected { Circle().fill(themeColor) }
//                }
//            )
//            .foregroundColor(isSelected ? .white : .black)
//            .onTapGesture { selectDate(date) }
//    }
//    
//    // Logic Seleksi
//    func selectDate(_ date: Date) {
//        if startDate == nil {
//            startDate = date
//        } else if endDate == nil && date >= startDate! {
//            endDate = date
//        } else if endDate == nil && date < startDate! {
//            startDate = date
//        } else {
//            startDate = date
//            endDate = nil
//        }
//    }
//    
//    func isDateSelected(_ date: Date) -> Bool {
//        guard let start = startDate else { return false }
//        if calendar.isDate(date, inSameDayAs: start) { return true }
//        if let end = endDate, calendar.isDate(date, inSameDayAs: end) { return true }
//        return false
//    }
//    
//    func isDateInRange(_ date: Date) -> Bool {
//        guard let start = startDate, let end = endDate else { return false }
//        return date >= start && date <= end
//    }
//
//    func getMonthDate(offset: Int) -> Date? {
//        return calendar.date(byAdding: .month, value: offset, to: Date())
//    }
//    
//    func monthTitle(offset: Int) -> String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "MMMM yyyy"
//        guard let date = getMonthDate(offset: offset) else { return "" }
//        return formatter.string(from: date)
//    }
//    
//    func daysInMonth(offset: Int) -> [Date?] {
//        guard let monthDate = getMonthDate(offset: offset) else { return [] }
//        let components = calendar.dateComponents([.year, .month], from: monthDate)
//        guard let startOfMonth = calendar.date(from: components),
//              let range = calendar.range(of: .day, in: .month, for: startOfMonth) else { return [] }
//        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
//        let leadingSpaces = firstWeekday - 1
//        var days: [Date?] = Array(repeating: nil, count: leadingSpaces)
//        for day in range {
//            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
//                days.append(date)
//            }
//        }
//        return days
//    }
//}
