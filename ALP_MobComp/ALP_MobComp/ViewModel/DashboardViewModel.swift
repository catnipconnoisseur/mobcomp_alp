import Foundation
import FirebaseDatabase
import FirebaseAuth
import SwiftUI

class DashboardViewModel: ObservableObject {
    // DATA UTAMA
    @Published var projects: [ProjectModel] = []
    @Published var transactions: [Transaction] = []
    @Published var userName: String = "User"
    
    // STATISTIK
    @Published var totalIncome: Double = 0
    @Published var totalUnpaid: Double = 0
    @Published var totalPaid: Double = 0
    @Published var activeProjectsCount: Int = 0
    
    // CHART DATA
    @Published var weeklyIncome: [Double] = [0,0,0,0,0,0,0] // Sun-Sat
    @Published var incomeSourceData: [(platform: String, amount: Double, color: Color)] = []
    
    // UI STATE
    @Published var isLoading = false
    
    private let dbRef = Database.database().reference()
    private var userId: String? { Auth.auth().currentUser?.uid }
    
    init() {
        fetchData()
    }
    
    func fetchData() {
        guard let uid = userId else { return }
        isLoading = true
        
        let group = DispatchGroup()
        
        // 1. Ambil Profil User
        group.enter()
        dbRef.child("users").child(uid).observeSingleEvent(of: .value) { snapshot in
            if let value = snapshot.value as? [String: Any] {
                self.userName = value["fullName"] as? String ?? "User"
            }
            group.leave()
        }
        
        // 2. Ambil Projects
        group.enter()
        dbRef.child("users").child(uid).child("projects").observe(.value) { snapshot in
            var loaded: [ProjectModel] = []
            for child in snapshot.children {
                if let snap = child as? DataSnapshot, let item = ProjectModel(snapshot: snap) {
                    loaded.append(item)
                }
            }
            self.projects = loaded
            group.leave()
        }
        
        // 3. Ambil Transactions
        group.enter()
        dbRef.child("users").child(uid).child("transactions").observe(.value) { snapshot in
            var loaded: [Transaction] = []
            for child in snapshot.children {
                if let snap = child as? DataSnapshot, let item = Transaction(snapshot: snap) {
                    loaded.append(item)
                }
            }
            self.transactions = loaded
            group.leave()
        }
        
        group.notify(queue: .main) {
            self.calculateStats()
            self.isLoading = false
        }
    }
    
    func calculateStats() {
        // 1. Hitung Status Row
        // Unpaid = Project yang statusnya true
        self.totalUnpaid = projects.filter { $0.status == true }.reduce(0) { $0 + $1.amount.cleanAmount }
        
        // Paid = Ambil dari total transaksi (lebih akurat) atau project yang statusnya false
        // Kita hitung manual dari project yang statusnya false (Paid)
        self.totalPaid = projects.filter { $0.status == false }.reduce(0) { $0 + $1.amount.cleanAmount }
        
        // Total Income (Sama dengan Paid untuk dashboard ini)
        self.totalIncome = totalPaid
        
        // Active Projects = Ongoing (Belum complete)
        self.activeProjectsCount = projects.filter { !$0.isCompleted }.count
        
        // 2. Hitung Weekly Income Chart
        calculateWeeklyIncome()
        
        // 3. Hitung Donut Chart
        calculatePlatformSource()
    }
    
    private func calculateWeeklyIncome() {
        // Reset
        var weekData = [Double](repeating: 0, count: 7)
        let calendar = Calendar.current
        
        // Filter transaksi 7 hari terakhir
        for trans in transactions {
            let formatter = DateFormatter()
            formatter.dateFormat = "d MMM, yyyy"
            if let date = formatter.date(from: trans.date) {
                // Cek apakah dalam minggu ini
                if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
                    let weekday = calendar.component(.weekday, from: date) // 1 = Sun, 7 = Sat
                    
                    // Cari nilai uangnya dari project terkait
                    if let project = projects.first(where: { $0.id == trans.projectId }) {
                        weekData[weekday - 1] += project.amount.cleanAmount
                    }
                }
            }
        }
        // Normalize agar grafik terlihat bagus (max value 100-ish)
        self.weeklyIncome = weekData
    }
    
    private func calculatePlatformSource() {
        var dict: [String: Double] = [:]
        var total: Double = 0
        
        // Hitung dari Transaksi (Uang masuk saja)
        for trans in transactions {
            if let project = projects.first(where: { $0.id == trans.projectId }) {
                let amount = project.amount.cleanAmount
                let platform = trans.platformIcon.contains("fiverr") ? "Fiverr" : (trans.platformIcon.contains("upwork") ? "Upwork" : "Manual")
                
                dict[platform, default: 0] += amount
                total += amount
            }
        }
        
        let colors: [Color] = [
            Color(red: 0.15, green: 0.45, blue: 0.25),
            Color(red: 0.4, green: 0.7, blue: 0.4),
            Color(red: 0.8, green: 0.9, blue: 0.8)
        ]
        
        self.incomeSourceData = dict.enumerated().map { (idx, item) in
            (platform: item.key, amount: item.value, color: colors[idx % colors.count])
        }.sorted { $0.amount > $1.amount }
    }
}
