//
//  ReportView.swift
//  ALP_MobComp
//
//  Created by student on 27/11/25.
//

import SwiftUI
import Charts // WAJIB: Pastikan iOS 16+

struct ReportView: View {
    @StateObject private var viewModel = ReportViewModel()
    
    // State untuk PDF
    @State private var pdfURL: URL?
    @State private var showShareSheet = false
    
    let themeGreen = Color(red: 0.15, green: 0.45, blue: 0.25)
    let bgGray = Color(uiColor: .systemGroupedBackground)
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                bgGray.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            
                            // MARK: - SECTION 1: HEADER & FILTER
                            ZStack(alignment: .top) {
                                ReportHeaderView(themeGreen: themeGreen) {
                                    exportToPDF()
                                }
                                
                                ReportFilterCard(viewModel: viewModel, themeGreen: themeGreen)
                                    .padding(.top, 100)
                                    .padding(.horizontal, 20)
                            }
                            .zIndex(1)
                            
                            // MARK: - SECTION 2: CONTENT
                            DashboardContentView(viewModel: viewModel, themeGreen: themeGreen)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 100)
                        }
                    }
                    .ignoresSafeArea(edges: .top)
                    .refreshable {
                        viewModel.fetchData()
                    }
                }
            }
        }
        .onAppear {
            viewModel.fetchData()
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = pdfURL {
                ShareSheet(items: [url])
            }
        }
    }
    
    // MARK: - EXPORT PDF LOGIC
    @MainActor
    func exportToPDF() {
        let printView = VStack(spacing: 20) {
            Text("Financial Report")
                .font(.largeTitle).fontWeight(.bold).foregroundColor(themeGreen)
            
            Text("Period: \(viewModel.startDate.formatted(date: .abbreviated, time: .omitted)) - \(viewModel.endDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.subheadline).foregroundColor(.gray)
            
            Divider()
            
            DashboardContentView(viewModel: viewModel, themeGreen: themeGreen)
        }
        .padding(40)
        .frame(width: 595, height: 842)
        .background(Color.white)
        
        let renderer = ImageRenderer(content: printView)
        renderer.scale = 3.0
        
        if let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent("InvoSync_Report.pdf") {
            renderer.render { size, context in
                var box = CGRect(x: 0, y: 0, width: size.width, height: size.height)
                guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
                
                pdf.beginPDFPage(nil)
                context(pdf)
                pdf.endPDFPage()
                pdf.closePDF()
            }
            self.pdfURL = url
            self.showShareSheet = true
        }
    }
}

// MARK: - DASHBOARD CONTENT
struct DashboardContentView: View {
    @ObservedObject var viewModel: ReportViewModel
    var themeGreen: Color
    
    var body: some View {
        VStack(spacing: 20) {
            SummaryStatsView(viewModel: viewModel, themeGreen: themeGreen)
            
            if !viewModel.incomeHistory.isEmpty {
                IncomeTrendChart(data: viewModel.incomeHistory, themeGreen: themeGreen)
            } else {
                EmptyChartState(title: "No Income Data", icon: "chart.xyaxis.line")
            }
            
            if !viewModel.platformData.isEmpty {
                PlatformDonutChart(data: viewModel.platformData, totalIncome: viewModel.totalIncome)
            }
            
            RecentTransactionsList(viewModel: viewModel, themeGreen: themeGreen)
        }
    }
}

// MARK: - COMPONENTS

struct ReportHeaderView: View {
    var themeGreen: Color
    var onDownload: () -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            Spacer().frame(height: 60)
            HStack {
                Text("Financial Report")
                    .font(.largeTitle).fontWeight(.bold).foregroundColor(.white)
                Spacer()
                Button(action: { onDownload() }) {
                    Image(systemName: "square.and.arrow.up.fill")
                        .resizable().scaledToFit().frame(width: 20, height: 20)
                        .foregroundColor(themeGreen).padding(10).background(Color.white).clipShape(Circle())
                }
            } .padding(.vertical, 20)
            Spacer().frame(height: 120)
        }
        .padding(.horizontal, 24)
        .background(themeGreen)
        .clipShape(ReportRoundedCorner(radius: 30, corners: [.bottomLeft, .bottomRight]))
        .ignoresSafeArea()
    }
}

struct ReportFilterCard: View {
    @ObservedObject var viewModel: ReportViewModel
    var themeGreen: Color
    let periods = ["7 Days", "30 Days", "This Year"]
    @State private var selectedPeriod = "30 Days"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Filter Period").font(.headline)
            
            ReportDatePickerView(
                startDate: Binding(
                    get: { viewModel.startDate },
                    set: { val in if let v = val { viewModel.startDate = v } }
                ),
                endDate: Binding(
                    get: { viewModel.endDate },
                    set: { val in if let v = val { viewModel.endDate = v } }
                ),
                onSave: {
                    viewModel.calculateStats()
                    selectedPeriod = "Custom"
                },
                themeColor: themeGreen
            )
            
            HStack {
                ForEach(periods, id: \.self) { period in
                    Button(action: { applyQuickFilter(period) }) {
                        Text(period).font(.caption).fontWeight(.bold)
                            .padding(.vertical, 8).padding(.horizontal, 16)
                            .background(selectedPeriod == period ? themeGreen : Color.clear)
                            .foregroundColor(selectedPeriod == period ? .white : .gray)
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(themeGreen, lineWidth: 1))
                            .cornerRadius(20)
                    }
                }
            }
        }
        .padding(20).background(Color.white).cornerRadius(20)
        .padding(.top, 40)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    func applyQuickFilter(_ period: String) {
        selectedPeriod = period
        let calendar = Calendar.current
        let today = Date()
        viewModel.endDate = today
        switch period {
        case "7 Days": viewModel.startDate = calendar.date(byAdding: .day, value: -7, to: today)!
        case "30 Days": viewModel.startDate = calendar.date(byAdding: .day, value: -30, to: today)!
        case "This Year":
            let components = calendar.dateComponents([.year], from: today)
            viewModel.startDate = calendar.date(from: components)!
        default: break
        }
        viewModel.calculateStats()
    }
}

// MARK: - CHARTS

struct SummaryStatsView: View {
    @ObservedObject var viewModel: ReportViewModel
    var themeGreen: Color
    
    var body: some View {
        HStack(spacing: 12) {
            statCard(title: "Income", amount: viewModel.totalIncome, color: themeGreen, icon: "arrow.up.right.circle.fill")
            VStack(spacing: 12) {
                statCardSmall(title: "Pending", amount: viewModel.totalPending, color: .orange)
                statCardSmall(title: "Transactions", amount: Double(viewModel.totalPaidCount), color: .blue, isCount: true)
            }
        }.frame(height: 140)
    }
    
    func statCard(title: String, amount: Double, color: Color, icon: String) -> some View {
        VStack(alignment: .leading) {
            HStack { Image(systemName: icon).font(.title2).foregroundColor(color); Spacer() }
            Spacer()
            Text(title).font(.caption).foregroundColor(.gray)
            Text(amount.toRupiah).font(.title3).fontWeight(.bold).minimumScaleFactor(0.8)
        }
        .padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.white).cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.2), lineWidth: 1))
    }
    
    func statCardSmall(title: String, amount: Double, color: Color, isCount: Bool = false) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title).font(.caption2).foregroundColor(.gray)
                Text(isCount ? "\(Int(amount))" : amount.toRupiah).font(.subheadline).fontWeight(.bold).foregroundColor(color)
            }
            Spacer()
        }
        .padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.white).cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.2), lineWidth: 1))
    }
}

struct IncomeTrendChart: View {
    var data: [(date: Date, amount: Double)]
    var themeGreen: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Income Trend").font(.headline).padding(.bottom, 5)
            Chart {
                ForEach(data, id: \.date) { item in
                    AreaMark(x: .value("Date", item.date), y: .value("Amount", item.amount))
                        .foregroundStyle(LinearGradient(colors: [themeGreen.opacity(0.5), themeGreen.opacity(0.0)], startPoint: .top, endPoint: .bottom))
                        .interpolationMethod(.catmullRom)
                    LineMark(x: .value("Date", item.date), y: .value("Amount", item.amount))
                        .foregroundStyle(themeGreen)
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 3))
                }
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic) { value in
                    AxisGridLine()
                    AxisValueLabel() { if let amount = value.as(Double.self) { Text("\(Int(amount / 1000))k") } }
                }
            }
        }.padding().background(Color.white).cornerRadius(20)
    }
}

struct PlatformDonutChart: View {
    var data: [(platform: String, amount: Double, color: Color)]
    var totalIncome: Double
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Income Source").font(.headline).padding(.bottom, 5)
            HStack {
                Chart(data, id: \.platform) { item in
                    SectorMark(angle: .value("Amount", item.amount), innerRadius: .ratio(0.6), angularInset: 1.5)
                        .foregroundStyle(item.color).cornerRadius(5)
                }.frame(width: 130, height: 130)
                Spacer()
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(data, id: \.platform) { item in
                        HStack {
                            Circle().fill(item.color).frame(width: 8, height: 8)
                            Text(item.platform).font(.caption).foregroundColor(.gray)
                            Spacer()
                            Text(totalIncome > 0 ? "\(Int((item.amount / totalIncome) * 100))%" : "0%").font(.caption).fontWeight(.bold)
                        }
                    }
                }.frame(maxWidth: .infinity)
            }
        }.padding().background(Color.white).cornerRadius(20)
    }
}

struct RecentTransactionsList: View {
    @ObservedObject var viewModel: ReportViewModel
    var themeGreen: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Recent Transactions").font(.headline).padding(.bottom, 5)
            if viewModel.transactions.isEmpty {
                Text("No transactions in this period.").font(.caption).foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .center).padding()
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.transactions.prefix(5)) { trans in
                        HStack {
                            Image(systemName: "arrow.down.left.circle.fill").font(.title2).foregroundColor(themeGreen)
                            VStack(alignment: .leading) {
                                Text(trans.title).font(.subheadline).fontWeight(.semibold).lineLimit(1)
                                Text(trans.date).font(.caption).foregroundColor(.gray)
                            }
                            Spacer()
                            Text("Paid").font(.caption).fontWeight(.bold).padding(6)
                                .background(themeGreen.opacity(0.1)).foregroundColor(themeGreen).cornerRadius(6)
                        }
                        .padding()
                        Divider()
                    }
                }.background(Color.white).cornerRadius(16)
            }
        }
    }
}

struct EmptyChartState: View {
    var title: String
    var icon: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon).font(.largeTitle).foregroundColor(.gray.opacity(0.3))
            Text(title).font(.caption).foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity).frame(height: 200).background(Color.white).cornerRadius(20)
    }
}

// MARK: - CUSTOM DATE PICKER (Updated & Renamed)
// MARK: - CUSTOM DATE PICKER (Wrapper)

struct ReportDatePickerView: View {
    @Binding var startDate: Date?
    @Binding var endDate: Date?
    var onSave: () -> Void
    var themeColor: Color

    @State private var showCalendar = false

    var body: some View {
        Button(action: { showCalendar = true }) {
            HStack {
                Image(systemName: "calendar").foregroundColor(themeColor)
                
                if let start = startDate {
                    if let end = endDate {
                        // Jika ada Start & End
                        Text("\(formatDate(start)) - \(formatDate(end))")
                    } else {
                        // Jika baru pilih Start
                        Text("\(formatDate(start)) - ...")
                    }
                } else {
                    Text("Select Date Range")
                }
                
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundColor(.gray)
            }
            .foregroundColor(.black)
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(10)
        }
        .sheet(isPresented: $showCalendar) {
            VStack {
                // Kalender Grid
                ReportCalendarGrid(startDate: $startDate, endDate: $endDate, themeColor: themeColor)
                    .padding()
                
                Spacer()
                
                // Tombol Apply
                Button(action: {
                    showCalendar = false
                    onSave() // Refresh data
                }) {
                    Text("Apply Filter")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(themeColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding()
                // Tombol disable jika StartDate belum dipilih
                .disabled(startDate == nil)
                .opacity(startDate == nil ? 0.5 : 1)
            }
            .presentationDetents([.medium])
        }
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - CALENDAR GRID (UNLIMITED RANGE)

struct ReportCalendarGrid: View {
    @Binding var startDate: Date?
    @Binding var endDate: Date?
    let themeColor: Color
    
    @State private var currentMonthOffset = 0
    let calendar = Calendar.current
    let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
    var body: some View {
        VStack {
            // NAVIGASI BULAN (Bisa mundur/maju tanpa batas)
            HStack {
                Button(action: { currentMonthOffset -= 1 }) {
                    Image(systemName: "chevron.left").foregroundColor(.black).padding()
                }
                Spacer()
                Text(monthTitle(offset: currentMonthOffset))
                    .font(.headline)
                Spacer()
                Button(action: { currentMonthOffset += 1 }) {
                    Image(systemName: "chevron.right").foregroundColor(.black).padding()
                }
            }
            .padding(.bottom, 10)
            
            // NAMA HARI
            HStack {
                ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                    Text(day).font(.caption).foregroundColor(.gray).frame(maxWidth: .infinity)
                }
            }
            
            // GRID TANGGAL
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(daysInMonth(offset: currentMonthOffset), id: \.self) { date in
                    if let date = date {
                        DayCellView(date: date)
                    } else {
                        Text("").frame(height: 35)
                    }
                }
            }
        }
        .onAppear {
            // Saat dibuka, otomatis lompat ke bulan Start Date (jika ada)
            if let start = startDate {
                let diff = calendar.dateComponents([.month], from: Date(), to: start).month ?? 0
                currentMonthOffset = diff
            }
        }
    }
    
    // VIEW UNTUK SEL TANGGAL
    func DayCellView(date: Date) -> some View {
        // Normalisasi ke jam 00:00 agar perbandingan akurat
        let cellDate = calendar.startOfDay(for: date)
        let start = startDate.map { calendar.startOfDay(for: $0) }
        let end = endDate.map { calendar.startOfDay(for: $0) }
        
        // Logic Visual
        let isStart = start == cellDate
        let isEnd = end == cellDate
        
        var isBetween = false
        if let s = start, let e = end {
            // Warnai range di antara start & end
            if s < e {
                isBetween = cellDate > s && cellDate < e
            } else {
                // Handle jika user memilih terbalik (End < Start) -> Walaupun logic selectDate mencegah ini
                isBetween = cellDate > e && cellDate < s
            }
        }
        
        return Text("\(calendar.component(.day, from: date))")
            .font(.system(size: 14, weight: .medium))
            .frame(width: 35, height: 35)
            .background(
                ZStack {
                    if isBetween { Circle().fill(themeColor.opacity(0.2)) }
                    if isStart || isEnd { Circle().fill(themeColor) }
                }
            )
            .foregroundColor((isStart || isEnd) ? .white : .black)
            .onTapGesture {
                selectDate(date)
            }
    }
    
    // MARK: - LOGIC PEMILIHAN TANGGAL (FIXED)
    func selectDate(_ date: Date) {
        let selected = calendar.startOfDay(for: date)
        
        if startDate != nil && endDate != nil {
            // KONDISI 1: Sudah ada Range penuh -> Reset total, mulai baru
            startDate = selected
            endDate = nil
        }
        else if let start = startDate {
            // KONDISI 2: Sudah ada Start, user pilih tanggal kedua
            let startNormalized = calendar.startOfDay(for: start)
            
            if selected < startNormalized {
                // User klik tanggal SEBELUM Start -> Geser Start ke tanggal baru ini
                startDate = selected
                // End tetap nil
            } else if selected > startNormalized {
                // User klik tanggal SETELAH Start -> Set sebagai End
                endDate = selected
            } else {
                // User klik tanggal yang SAMA -> Bisa deselect atau biarkan
                // Disini kita biarkan jadi start saja
                startDate = selected
                endDate = nil
            }
        }
        else {
            // KONDISI 3: Belum ada pilihan -> Set Start
            startDate = selected
        }
    }

    // HELPER KALENDER
    func getMonthDate(offset: Int) -> Date? {
        let today = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .month, value: offset, to: today)
    }
    
    func monthTitle(offset: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        guard let date = getMonthDate(offset: offset) else { return "" }
        return formatter.string(from: date)
    }
    
    func daysInMonth(offset: Int) -> [Date?] {
        guard let monthDate = getMonthDate(offset: offset) else { return [] }
        let components = calendar.dateComponents([.year, .month], from: monthDate)
        guard let startOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: startOfMonth) else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        let leadingSpaces = firstWeekday - 1
        var days: [Date?] = Array(repeating: nil, count: leadingSpaces)
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }
        return days
    }
}

// MARK: - HELPERS (Renamed)

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Ganti nama jadi ReportRoundedCorner
struct ReportRoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

#Preview {
    ReportView()
}
