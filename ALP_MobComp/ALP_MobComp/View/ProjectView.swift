//
//  ProjectView.swift
//  ALP_MobComp
//
//  Created by student on 27/11/25.
//

import SwiftUI

struct ProjectView: View {
    // 1. Panggil ViewModel
    @StateObject private var projectVM = ProjectViewModel()
    
    // 2. STATE UNTUK NAVIGASI AMAN (Supaya tidak mental saat data berubah)
    @State private var selectedProjectToView: ProjectModel?
    @State private var navigateToDetail = false
    
    // 3. LOGIC FILTER ONGOING
    // Syarat Ongoing: Project yang BELUM (Paid DAN Done).
    // Jika salah satu belum (misal udah Done tapi belum Paid), tetap dianggap Ongoing.
    var ongoingProjectsList: [ProjectModel] {
        return projectVM.projects.filter { project in
            let isPaid = (project.status == false) // false = paid
            let isDone = project.isCompleted
            
            let isHistory = isPaid && isDone
            
            return !isHistory // Tampilkan jika BUKAN history
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading) {
                    
                    // HEADER TITLE
                    Text("Projects")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                        .padding(.horizontal)
                        .padding(.top)
                    
                    // ONGOING PROJECTS TITLE
                    HStack {
                        Text("Ongoing Project")
                            .font(.title2.bold())
                            .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                        
                        // Hitung jumlah data yang sudah difilter
                        Text("\(ongoingProjectsList.count)")
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                            .padding(7)
                            .background(
                                Circle()
                                    .fill(Color(red: 0.15, green: 0.45, blue: 0.25))
                            )
                        Spacer()
                        
                        NavigationLink(destination: OngoingProjectListView()) {
                            Text("See All")
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // CAROUSEL CARD (ONGOING ONLY)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            
                            if projectVM.isLoading {
                                ProgressView()
                                    .frame(width: UIScreen.main.bounds.width * 0.85, height: 180)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(14)
                                
                            } else if ongoingProjectsList.isEmpty {
                                // EMPTY STATE
                                VStack(spacing: 10) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.largeTitle)
                                        .foregroundColor(.green.opacity(0.6))
                                    Text("All projects completed!")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(width: UIScreen.main.bounds.width * 0.85, height: 180)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(14)
                                
                            } else {
                                // LOOP DATA YANG SUDAH DIFILTER
                                ForEach(ongoingProjectsList.prefix(5)) { project in
                                    
                                    // PAKE BUTTON AGAR NAVIGASI AMAN
                                    Button(action: {
                                        self.selectedProjectToView = project
                                        self.navigateToDetail = true
                                    }) {
                                        ProjectCardView(project: project)
                                            .frame(width: UIScreen.main.bounds.width * 0.85)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 10)
                    }
                    
                    // NAVIGASI TERSEMBUNYI (RAHASIA AGAR TIDAK MENTAL)
                    NavigationLink(isActive: $navigateToDetail) {
                        if let project = selectedProjectToView {
                            DetailProjectView(project: project)
                                .environmentObject(projectVM)
                        }
                    } label: {
                        EmptyView()
                    }
                    
                    // BUTTON CREATE
                    NewProjectPromptView()
                    
                    // TRANSACTIONS SECTION (HANYA YANG UDAH BAYAR)
                    // Data diambil dari projectVM.transactions yang otomatis terisi saat Mark as Paid
                    HStack {
                        Text("Transaction History")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                        Spacer()
                        NavigationLink(destination: TransactionListView()) {
                            Text("See All")
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    VStack(spacing: 12) {
                        if projectVM.transactions.isEmpty {
                            // EMPTY STATE TRANSAKSI
                            VStack(spacing: 16) {
                                Image(systemName: "list.clipboard")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.5))
                                VStack(spacing: 4) {
                                    Text("No Transactions Yet")
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                    Text("Payments you mark as 'Paid' will appear here.")
                                        .font(.caption)
                                        .foregroundColor(.gray.opacity(0.8))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.05))
                            )
                            .padding(.horizontal)
                            
                        } else {
                            // LIST TRANSAKSI (Prefix 5)
                            ForEach(projectVM.transactions.prefix(5)) { transaction in
                                TransactionRowView(transaction: transaction)
                                    .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.top, 10)
                }
                .padding(.bottom, 40)
            }
            .padding(.bottom, 20)
            .navigationBarHidden(true)
            .onAppear {
                // FETCH DATA SAAT MUNCUL
                projectVM.fetchProjects()
                projectVM.fetchTransactions()
            }
        }
    }
}

// MARK: - COMPONENTS (TIDAK BERUBAH)

struct SearchBarView: View {
    @State private var searchText: String = ""
    @State private var showFilterSheet: Bool = false
    @State private var selectedPlatform: String = "All"
    @State private var paymentStatus: String = "All"
    @State private var invoiceStatus: String = "All"
    @State private var sorting: String = "Tanggal Terbaru"
        
    let platformOptions = ["All", "Upwork", "Fiverr", "Manual"]
    let paymentOptions = ["All", "Paid", "Unpaid"]
    let invoiceOptions = ["All", "With Invoice", "No Invoice"]
    let sortingOptions = ["Tanggal Terbaru", "Nama Proyek", "Nilai Proyek"]
    
    var body: some View {
            VStack {
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.gray)
                        TextField("Search", text: $searchText)
                    }
                    .padding(10).background(Color(.systemGray6)).cornerRadius(10)
                    
                    Button(action: { showFilterSheet.toggle() }) {
                        Image(systemName: "slider.horizontal.3").font(.title2).foregroundColor(Color.black)
                    }
                    .padding(.leading, 8)
                    .sheet(isPresented: $showFilterSheet) {
                        FilterSheetView(selectedPlatform: $selectedPlatform, paymentStatus: $paymentStatus, invoiceStatus: $invoiceStatus, sorting: $sorting, platformOptions: platformOptions, paymentOptions: paymentOptions, invoiceOptions: invoiceOptions, sortingOptions: sortingOptions)
                    }
                }.padding(.horizontal)
            }
        }
    }

struct FilterSheetView: View {
    @Binding var selectedPlatform: String
    @Binding var paymentStatus: String
    @Binding var invoiceStatus: String
    @Binding var sorting: String
    
    let platformOptions: [String]
    let paymentOptions: [String]
    let invoiceOptions: [String]
    let sortingOptions: [String]
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Platform")) {
                    Picker("Platform", selection: $selectedPlatform) { ForEach(platformOptions, id: \.self) { item in Text(item) } }
                }
                Section(header: Text("Status Pembayaran")) {
                    Picker("Pembayaran", selection: $paymentStatus) { ForEach(paymentOptions, id: \.self) { item in Text(item) } }
                }
                Section(header: Text("Status Invoice")) {
                    Picker("Invoice", selection: $invoiceStatus) { ForEach(invoiceOptions, id: \.self) { item in Text(item) } }
                }
            }
            .navigationTitle("Filter")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

struct ProjectCardView: View {
    let project: ProjectModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(project.title).font(.headline).foregroundColor(.white).lineLimit(1)
                Spacer()
                Text(project.status ? "Unpaid" : "Paid")
                    .font(.caption2).fontWeight(.bold)
                    .padding(.horizontal, 10).padding(.vertical, 7)
                    .background(project.status ? Color.red.opacity(0.7) : Color.green.opacity(0.7))
                    .cornerRadius(15).foregroundColor(.white)
            }
            .padding().frame(maxWidth: .infinity).background(Color(red: 0.15, green: 0.45, blue: 0.25))
            .clipShape(RoundedCorner(radius: 14, corners: [.topLeft, .topRight]))
            
            VStack(alignment: .leading, spacing: 12) {
                Text(project.description).font(.subheadline).foregroundColor(.black.opacity(0.85))
                    .lineLimit(2).frame(height: 40, alignment: .topLeading)
                
                HStack(spacing: 6) {
                    if UIImage(named: project.platformIcon) != nil {
                        Image(project.platformIcon).resizable().frame(width: 18, height: 18).clipShape(Circle())
                    } else {
                        Image(systemName: "globe").resizable().frame(width: 18, height: 18).foregroundColor(.gray)
                    }
                    Text("\(project.client)").font(.caption.bold()).foregroundColor(.black)
                }
                
                HStack {
                    Label(project.date, systemImage: "calendar").font(.caption).foregroundColor(.black)
                    Spacer()
                    Label(project.amount, systemImage: "banknote").font(.caption).foregroundColor(.black)
                }
                Divider().background(Color.black.opacity(0.5))
                HStack {
                    Text("No invoice yet").font(.caption).foregroundColor(.black.opacity(0.75))
                    Spacer()
                    Button(action: {}) {
                        Label("Generate Invoice", systemImage: "plus").font(.caption)
                            .padding(.vertical, 7).padding(.horizontal, 10)
                            .background(Color.green).cornerRadius(15).foregroundColor(.white)
                    }
                }
            }.padding(15)
        }
        .frame(width: UIScreen.main.bounds.width * 0.85).background(Color.white).cornerRadius(14).shadow(radius: 5, x: 2, y: 2)
    }
}

struct NewProjectPromptView: View {
    var body: some View {
        HStack {
            Text("Have your own project not from platform?").font(.footnote)
            Spacer()
            NavigationLink(destination: CreateProjectView()) {
                Label("Create Project", systemImage: "plus").font(.caption)
                    .padding(.vertical, 10).padding(.horizontal, 10)
                    .background(Color(red: 0.15, green: 0.45, blue: 0.25)).cornerRadius(8).foregroundColor(.white)
            }
        }.padding(.horizontal).padding(.top)
    }
}

struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        HStack {
            if UIImage(named: transaction.platformIcon) != nil {
                Image(transaction.platformIcon).resizable().frame(width: 40, height: 40).clipShape(Circle())
            } else {
                Image(systemName: "doc.text.fill").resizable().frame(width: 30, height: 35).foregroundColor(.gray).padding(5)
            }
            VStack(alignment: .leading) {
                Text(transaction.title).font(.headline).lineLimit(1)
                Text(transaction.date).font(.caption).foregroundColor(.gray)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(transaction.status).font(.subheadline).fontWeight(.bold).foregroundColor(.green)
                Text(transaction.invoiceNumber).font(.caption).foregroundColor(.gray)
            }
        }.padding(.vertical, 6)
    }
}

#Preview {
    ProjectView()
}
