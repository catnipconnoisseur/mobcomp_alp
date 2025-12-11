import SwiftUI

struct DashboardView: View {
    // 1. Panggil ViewModel (Otak Database)
    @StateObject private var viewModel = DashboardViewModel()
    
    // Warna Tema
    let themeGreen = Color(red: 0.15, green: 0.45, blue: 0.25)
    let bgGray = Color(uiColor: .systemGroupedBackground)
    
    // State Tab Project
    @State private var selectedProjectTab: String = "Needs Invoice"
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                bgGray.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            
                            // MARK: - 1. HEADER & INCOME CARD
                            ZStack(alignment: .top) {
                                // Data User dari ViewModel
                                HeaderView(
                                    themeGreen: themeGreen,
                                    userName: viewModel.userName,
                                    activeCount: viewModel.activeProjectsCount
                                )
                                
                                // Data Income & Grafik dari ViewModel
                                TotalIncomeCardUI(
                                    themeGreen: themeGreen,
                                    totalIncome: viewModel.totalIncome,
                                    weeklyData: viewModel.weeklyIncome
                                )
                                .padding(.top, 130)
                                .padding(.horizontal, 20)
                            }
                            .zIndex(1)
                            
                            // MARK: - 2. STATUS ROW (Data Real)
                            StatusRowUI(
                                unpaid: viewModel.totalUnpaid,
                                paid: viewModel.totalPaid
                            )
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                            
                            // MARK: - 3. PROJECT LIST (Filtered Real Data)
                            ProjectsSectionUI(
                                themeGreen: themeGreen,
                                selectedTab: $selectedProjectTab,
                                projects: viewModel.projects
                            )
                            .padding(.horizontal, 20)
                            
                            // MARK: - 4. INCOME SOURCE (Real Donut Chart)
                            if !viewModel.incomeSourceData.isEmpty {
                                IncomeSourceUI(
                                    themeGreen: themeGreen,
                                    data: viewModel.incomeSourceData,
                                    total: viewModel.totalIncome
                                )
                                .padding(.horizontal, 20)
                                .padding(.bottom, 120)
                            }
                        }
                    }
                    .ignoresSafeArea(edges: .top)
                    .refreshable {
                        viewModel.fetchData()
                    }
                }
                
                // MARK: - 5. FAB (Create Project)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        NavigationLink(destination: CreateProjectView()) {
                            Image(systemName: "plus")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(themeGreen)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
        }
        .onAppear {
            // Ambil data terbaru tiap kali dashboard muncul
            viewModel.fetchData()
        }
    }
}

// MARK: - --- COMPONENTS ---

// 1. HEADER VIEW
struct HeaderView: View {
    @EnvironmentObject var authVM: AuthViewModel
    var themeGreen: Color
    var userName: String
    var activeCount: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Spacer().frame(height: 70)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hi, \(userName.components(separatedBy: " ").first ?? userName)!")
                        .font(.title).fontWeight(.bold).foregroundColor(.white)
                    Text("Let's check your progress.")
                        .font(.subheadline).foregroundColor(.white.opacity(0.8))
                }
                Spacer()
                NavigationLink(destination: SettingsView().environmentObject(authVM)) {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 50, height: 50)
                        .foregroundColor(.white.opacity(0.2))
                        .background(Color.white)
                        .clipShape(Circle())
                }
            }
            
            Text("Today, \(Date().formatted(date: .abbreviated, time: .omitted)) | \(activeCount) Active Projects")
                .font(.caption).foregroundColor(.white.opacity(0.7)).padding(.top, 3)
            
            Spacer().frame(height: 110)
        }
        .padding(.horizontal, 24).padding(.bottom, 70)
        .background(themeGreen)
        .clipShape(RoundedCornerShape(radius: 30, corners: [.bottomLeft, .bottomRight]))
        .ignoresSafeArea()
    }
}

// 2. TOTAL INCOME CARD UI (Grafik Dinamis)
struct TotalIncomeCardUI: View {
    var themeGreen: Color
    var totalIncome: Double
    var weeklyData: [Double] // Data [Sun, Mon, ..., Sat]
    
    @State private var isThisMonth = true
    let days = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Total Income").font(.headline)
                Spacer()
                HStack(spacing: 0) {
                    Button(action: { isThisMonth = true }) {
                        Text("This Week").font(.caption).fontWeight(.medium) // Ubah label jadi Week agar sesuai data
                            .padding(.vertical, 8).padding(.horizontal, 12)
                            .background(isThisMonth ? Color.white : Color.clear)
                            .foregroundColor(isThisMonth ? .black : .gray)
                            .cornerRadius(20)
                            .shadow(color: isThisMonth ? .black.opacity(0.05) : .clear, radius: 2)
                    }
                    Button(action: { isThisMonth = false }) {
                        Text("This Year").font(.caption).fontWeight(.medium)
                            .padding(.vertical, 8).padding(.horizontal, 12)
                            .background(!isThisMonth ? Color.white : Color.clear)
                            .foregroundColor(!isThisMonth ? .black : .gray)
                            .cornerRadius(20)
                            .shadow(color: !isThisMonth ? .black.opacity(0.05) : .clear, radius: 2)
                    }
                }
                .padding(2).background(Color.gray.opacity(0.1)).cornerRadius(20)
            }
            
            // Total Income Real
            // Pastikan Anda sudah punya extension .toRupiah di project
            Text(totalIncome.toRupiah).font(.title).fontWeight(.bold).foregroundColor(themeGreen)
            
            // Grafik Batang Dinamis
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 8) {
                        GeometryReader { geo in
                            VStack {
                                Spacer()
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(LinearGradient(colors: [themeGreen.opacity(0.7), themeGreen], startPoint: .top, endPoint: .bottom))
                                    // Hitung tinggi berdasarkan data
                                    .frame(height: calculateBarHeight(value: weeklyData[i], maxHeight: geo.size.height))
                            }
                        }
                        .frame(height: 80)
                        
                        Text(days[i]).font(.caption2).foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                }
            }.frame(height: 110)
        }
        .padding(20).background(Color.white).cornerRadius(24)
        .padding(.top, 50)
        .shadow(color: .black.opacity(0.05), radius: 15, x: 0, y: 5)
    }
    
    // Helper untuk hitung tinggi batang agar proporsional
    func calculateBarHeight(value: Double, maxHeight: CGFloat) -> CGFloat {
        let maxVal = weeklyData.max() ?? 1
        if maxVal == 0 { return 5 } // Minimal height
        return CGFloat(value / maxVal) * maxHeight
    }
}

// 3. STATUS ROW UI
struct StatusRowUI: View {
    var unpaid: Double
    var paid: Double
    
    var body: some View {
        HStack(spacing: 12) {
            StatusCardUI(icon: "hourglass", color: .orange, title: "Unpaid", amount: unpaid.toRupiah, sub: "Needs Action")
            
            // Overdue bisa dihitung logicnya nanti, sementara placeholder atau mapping ke Unpaid
            StatusCardUI(icon: "exclamationmark.circle.fill", color: .red, title: "Overdue", amount: "Rp 0", sub: "On Track!")
            
            StatusCardUI(icon: "wallet.pass.fill", color: .green, title: "Paid", amount: paid.toRupiah, sub: "Great!")
        }
    }
}

struct StatusCardUI: View {
    var icon: String; var color: Color; var title: String; var amount: String; var sub: String
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon).font(.title2).foregroundColor(color)
                .padding(12).background(color.opacity(0.1)).clipShape(Circle())
            Text(title).font(.caption).fontWeight(.medium).foregroundColor(.gray)
            Text(amount).font(.system(size: 11, weight: .bold)).multilineTextAlignment(.center)
            if !sub.isEmpty { Text(sub).font(.system(size: 9, weight: .medium)).foregroundColor(color) }
        }
        .frame(maxWidth: .infinity).padding(.vertical, 20).background(Color.white).cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

// 4. PROJECTS SECTION UI (Data Real)
struct ProjectsSectionUI: View {
    var themeGreen: Color
    @Binding var selectedTab: String
    var projects: [ProjectModel]
    
    // Filter Data
    var filteredProjects: [ProjectModel] {
        if selectedTab == "Needs Invoice" {
            // Unpaid & Ongoing
            return projects.filter { $0.status == true && !$0.isCompleted }
        } else {
            // Upcoming Due (Contoh: Ambil 3 teratas yg ongoing, bisa disesuaikan logic tanggal)
            return projects.filter { !$0.isCompleted }.prefix(3).map { $0 }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Custom Tabs
            HStack(spacing: 0) {
                TabButton(title: "Needs Invoice", activeTab: $selectedTab, themeGreen: themeGreen)
                TabButton(title: "Upcoming Due", activeTab: $selectedTab, themeGreen: themeGreen)
            }.padding(.top, 15)
            
            Divider()
            
            // Project List Real
            VStack(spacing: 16) {
                if filteredProjects.isEmpty {
                    Text("No projects found.").font(.caption).foregroundColor(.gray).padding()
                } else {
                    ForEach(filteredProjects.prefix(3)) { project in
                        ProjectRowUI(title: project.title, client: project.client, themeGreen: themeGreen)
                        Divider()
                    }
                }
            }
            .padding(20)
        }
        .background(Color.white).cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

struct TabButton: View {
    let title: String
    @Binding var activeTab: String
    var themeGreen: Color
    
    var body: some View {
        Button(action: { withAnimation { activeTab = title } }) {
            VStack(spacing: 10) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(activeTab == title ? .semibold : .medium)
                    .foregroundColor(activeTab == title ? .black : .gray)
                
                Rectangle()
                    .fill(activeTab == title ? themeGreen : Color.clear)
                    .frame(height: 3)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct ProjectRowUI: View {
    var title: String
    var client: String
    var themeGreen: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Project: \(title)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Text("Client: \(client)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            
            NavigationLink(destination: GenerateInvoiceView()) {
                Text("Generate")
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(themeGreen)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(themeGreen, lineWidth: 1.5)
            )
        }
    }
}

// 5. INCOME SOURCE UI (Real Donut Logic)
struct IncomeSourceUI: View {
    var themeGreen: Color
    // Data dari ViewModel
    var data: [(platform: String, amount: Double, color: Color)]
    var total: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Income Source (All Time)").font(.headline)
            
            HStack(spacing: 25) {
                // DONUT CHART DINAMIS (Manual ZStack Trim)
                ZStack {
                    Circle().stroke(Color.gray.opacity(0.15), lineWidth: 25)
                    
                    // Kita perlu menghitung start & end trim untuk setiap data
                    ForEach(0..<data.count, id: \.self) { i in
                        Circle()
                            .trim(from: calculateStartTrim(index: i), to: calculateEndTrim(index: i))
                            .stroke(data[i].color, style: StrokeStyle(lineWidth: 25, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                }
                .frame(width: 120, height: 120)
                
                // LEGEND
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(data, id: \.platform) { item in
                        LegendItemUI(
                            color: item.color,
                            title: item.platform,
                            amount: "\(Int((item.amount / total) * 100))% (\(item.amount.toRupiah))"
                        )
                    }
                }
            }
        }
        .padding(25).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white).cornerRadius(24)
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
    
    // Helper Perhitungan Trim Donut
    func calculateStartTrim(index: Int) -> CGFloat {
        var start: Double = 0
        for i in 0..<index {
            start += data[i].amount / total
        }
        return CGFloat(start)
    }
    
    func calculateEndTrim(index: Int) -> CGFloat {
        return calculateStartTrim(index: index) + CGFloat(data[index].amount / total)
    }
}

struct LegendItemUI: View {
    var color: Color; var title: String; var amount: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle().fill(color).frame(width: 12, height: 12).padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline).fontWeight(.medium)
                Text(amount).font(.caption).foregroundColor(.gray)
            }
        }
    }
}

// Helper Shape
struct RoundedCornerShape: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

#Preview {
    DashboardView()
}
