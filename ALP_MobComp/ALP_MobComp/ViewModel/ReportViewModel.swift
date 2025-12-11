import Foundation
import FirebaseDatabase
import FirebaseAuth
import SwiftUI

class ReportViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var projects: [ProjectModel] = []
    
    // Data untuk UI Report
    @Published var totalIncome: Double = 0
    @Published var totalPending: Double = 0
    @Published var totalPaidCount: Int = 0
    
    // Data untuk Grafik
    @Published var incomeHistory: [(date: Date, amount: Double)] = []
    @Published var platformData: [(platform: String, amount: Double, color: Color)] = []
    
    @Published var isLoading = false
    
    private let dbRef = Database.database().reference()
    private var userId: String? { Auth.auth().currentUser?.uid }
    
    // FILTER VARIABLES
    @Published var startDate: Date = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
    @Published var endDate: Date = Date()
    
    init() {
        fetchData()
    }
    
    func fetchData() {
        guard let uid = userId else { return }
        isLoading = true
        
        let dispatchGroup = DispatchGroup()
        
        // 1. Ambil Transactions
        dispatchGroup.enter()
        dbRef.child("users").child(uid).child("transactions").observeSingleEvent(of: .value) { snapshot in
            var loadedTrans: [Transaction] = []
            for child in snapshot.children {
                if let snap = child as? DataSnapshot, let item = Transaction(snapshot: snap) {
                    loadedTrans.append(item)
                }
            }
            self.transactions = loadedTrans
            dispatchGroup.leave()
        }
        
        // 2. Ambil Projects
        dispatchGroup.enter()
        dbRef.child("users").child(uid).child("projects").observeSingleEvent(of: .value) { snapshot in
            var loadedProj: [ProjectModel] = []
            for child in snapshot.children {
                if let snap = child as? DataSnapshot, let item = ProjectModel(snapshot: snap) {
                    loadedProj.append(item)
                }
            }
            self.projects = loadedProj
            dispatchGroup.leave()
        }
        
        // 3. Hitung Statistik
        dispatchGroup.notify(queue: .main) {
            self.calculateStats()
            self.isLoading = false
        }
    }
    
    // MARK: - CALCULATION LOGIC (YANG DIPERBAIKI)
    func calculateStats() {
        // Filter Transaksi berdasarkan Tanggal
        let filteredTrans = transactions.filter { t in
            guard let date = dateFrom(string: t.date) else { return false }
            return date >= startDate && date <= endDate
        }
        
        // 1. Hitung Total Income (FIXED)
        // Kita hitung manual dengan mencari project aslinya untuk mendapatkan harga
        var incomeSum: Double = 0
        for trans in filteredTrans {
            if let project = projects.first(where: { $0.id == trans.projectId }) {
                incomeSum += project.amount.cleanAmount
            }
        }
        self.totalIncome = incomeSum
        
        // 2. Hitung Pending (Dari Project yg status == Unpaid/True)
        var pendingSum: Double = 0
        let pendingProjects = projects.filter { $0.status == true }
        for proj in pendingProjects {
            pendingSum += proj.amount.cleanAmount
        }
        self.totalPending = pendingSum
        
        self.totalPaidCount = filteredTrans.count
        
        // 3. Hitung Data Grafik
        generateIncomeHistory(from: filteredTrans)
        
        // 4. Hitung Platform Donut
        generatePlatformData(from: filteredTrans)
    }
    
    // Helper Date Formatter
    private func dateFrom(string: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM, yyyy"
        return formatter.date(from: string)
    }
    
    // Generate data untuk Wave Chart
    private func generateIncomeHistory(from transactions: [Transaction]) {
        var dict: [Date: Double] = [:]
        
        for t in transactions {
            if let date = dateFrom(string: t.date), let project = projects.first(where: { $0.id == t.projectId }) {
                let day = Calendar.current.startOfDay(for: date)
                dict[day, default: 0] += project.amount.cleanAmount
            }
        }
        
        let sorted = dict.sorted { $0.key < $1.key }
        self.incomeHistory = sorted.map { (date: $0.key, amount: $0.value) }
    }
    
    // Generate data untuk Donut Chart
    private func generatePlatformData(from transactions: [Transaction]) {
        var dict: [String: Double] = [:]
        
        for t in transactions {
            if let project = projects.first(where: { $0.id == t.projectId }) {
                let amount = project.amount.cleanAmount
                let platformName = cleanPlatformName(icon: t.platformIcon)
                dict[platformName, default: 0] += amount
            }
        }
        
        let colors: [Color] = [
            Color(red: 0.15, green: 0.45, blue: 0.25),
            Color(red: 0.4, green: 0.7, blue: 0.4),
            Color(red: 0.8, green: 0.9, blue: 0.8),
            .orange, .blue
        ]
        
        self.platformData = dict.enumerated().map { (index, element) in
            return (platform: element.key, amount: element.value, color: colors[index % colors.count])
        }.sorted { $0.amount > $1.amount }
    }
    
    private func cleanPlatformName(icon: String) -> String {
        if icon.contains("fiverr") { return "Fiverr" }
        if icon.contains("upwork") { return "Upwork" }
        if icon.contains("manual") { return "Manual" }
        return "Other"
    }
}
