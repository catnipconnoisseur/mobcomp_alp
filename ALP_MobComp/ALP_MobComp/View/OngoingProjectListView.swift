//
//  OngoingProjectListView.swift
//  ALP_MobComp
//
//  Created by student on 28/11/25.
//

import SwiftUI

struct OngoingProjectListView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var projectVM = ProjectViewModel()
    
    // STATE FILTER
    @State private var searchText = ""
    @State private var selectedTab: ProjectStage = .ongoing
    @State private var selectedPaymentFilter: PaymentFilter = .all
    
    // 🔥 STATE UNTUK NAVIGASI AMAN (Agar tidak mental)
    @State private var selectedProjectToView: ProjectModel?
    @State private var navigateToDetail = false
    
    enum ProjectStage: String, CaseIterable {
        case ongoing = "Ongoing"
        case history = "History"
    }
    
    enum PaymentFilter: String, CaseIterable {
        case all = "All"
        case unpaid = "Unpaid"
        case paid = "Paid"
    }
    
    // LOGIC FILTERING
    var filteredProjects: [ProjectModel] {
        return projectVM.projects.filter { project in
            let isDone = project.isCompleted
            let isPaid = (project.status == false)
            let isHistoryItem = isDone && isPaid
            
            // Filter Stage
            let stageMatch = (selectedTab == .history ? isHistoryItem : !isHistoryItem)
            
            // Filter Payment
            let paymentMatch: Bool
            switch selectedPaymentFilter {
            case .all: paymentMatch = true
            case .paid: paymentMatch = isPaid
            case .unpaid: paymentMatch = !isPaid
            }
            
            // Search
            let searchMatch = searchText.isEmpty ||
                              project.title.localizedCaseInsensitiveContains(searchText) ||
                              project.client.localizedCaseInsensitiveContains(searchText)
            
            return stageMatch && paymentMatch && searchMatch
        }
    }
    
    let themeGreen = Color(red: 0.15, green: 0.45, blue: 0.25)
    
    var body: some View {
        VStack(spacing: 0) {
            // HEADER
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left").font(.title2).fontWeight(.semibold).foregroundColor(themeGreen)
                }
                Spacer()
                Text("All Projects").font(.title2).fontWeight(.bold).foregroundColor(themeGreen)
                Spacer()
                Image(systemName: "chevron.left").opacity(0)
            }.padding()
            
            // SEARCH BAR
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.gray)
                TextField("Search project...", text: $searchText)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) { Image(systemName: "xmark.circle.fill").foregroundColor(.gray) }
                }
            }
            .padding(10).background(Color(.systemGray6)).cornerRadius(10).padding(.horizontal)
            
            // TAB SELECTOR
            Picker("Stage", selection: $selectedTab) {
                ForEach(ProjectStage.allCases, id: \.self) { stage in
                    Text(stage.rawValue).tag(stage)
                }
            }
            .pickerStyle(.segmented).padding()
            
            // FILTER CHIPS (PAID/UNPAID)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PaymentFilter.allCases, id: \.self) { filter in
                        Button(action: { withAnimation { selectedPaymentFilter = filter } }) {
                            Text(filter.rawValue)
                                .font(.subheadline).fontWeight(.medium)
                                .padding(.vertical, 8).padding(.horizontal, 16)
                                .background(selectedPaymentFilter == filter ? themeGreen : Color.clear)
                                .foregroundColor(selectedPaymentFilter == filter ? .white : .gray)
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(selectedPaymentFilter == filter ? themeGreen : Color.gray.opacity(0.3), lineWidth: 1))
                                .cornerRadius(20)
                        }
                    }
                }.padding(.horizontal)
            }.padding(.bottom, 10)
            
            // 🔥 LINK NAVIGASI TERSEMBUNYI (RAHASIA AGAR TIDAK MENTAL)
            // Link ini ditaruh DI LUAR List, jadi dia tetap hidup meski data di List berubah/hilang.
            NavigationLink(isActive: $navigateToDetail) {
                if let project = selectedProjectToView {
                    DetailProjectView(project: project)
                        .environmentObject(projectVM)
                }
            } label: {
                EmptyView()
            }

            // LIST PROJECT
            if projectVM.isLoading {
                Spacer(); ProgressView().tint(themeGreen); Spacer()
            } else if filteredProjects.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "tray").font(.system(size: 50)).foregroundColor(.gray.opacity(0.5))
                    Text("No \(selectedTab.rawValue.lowercased()) projects").foregroundColor(.gray)
                }
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(filteredProjects) { project in
                            
                            // 🔥 TOMBOL BIASA (BUKAN NavigationLink Langsung)
                            // Saat diklik, kita simpan datanya ke variabel state, lalu aktifkan link tersembunyi di atas.
                            Button(action: {
                                self.selectedProjectToView = project
                                self.navigateToDetail = true
                            }) {
                                ProjectCardView(project: project)
                                    .frame(maxWidth: .infinity).padding(.horizontal)
                            }
                            .buttonStyle(PlainButtonStyle()) // Agar efek kliknya natural
                        }
                    }
                    .padding(.vertical)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            projectVM.fetchProjects()
        }
    }
}

#Preview {
    OngoingProjectListView()
}
