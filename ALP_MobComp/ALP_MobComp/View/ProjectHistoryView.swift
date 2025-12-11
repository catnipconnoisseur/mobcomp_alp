import SwiftUI

struct ProjectHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var projectVM = ProjectViewModel()
    
    @State private var searchText = ""
    @State private var selectedStage: ProjectStage = .ongoing // Tab Atas
    @State private var selectedPayment: PaymentFilter = .all  // Chips Bawah
    
    enum ProjectStage: String, CaseIterable {
        case ongoing = "Ongoing"
        case completed = "History"
    }
    
    enum PaymentFilter: String, CaseIterable {
        case all = "All"
        case unpaid = "Unpaid"
        case paid = "Paid"
    }
    
    var filteredProjects: [ProjectModel] {
        return projectVM.projects.filter { project in
            // 1. Filter Stage (Ongoing / History)
            let isHistory = project.isCompleted
                        
                        // Jika Tab "Ongoing" dipilih, TAMPILKAN hanya yang !isCompleted (False)
                        // Jika Tab "History" dipilih, TAMPILKAN hanya yang isCompleted (True)
                        let stageMatch = (selectedStage == .completed ? isHistory : !isHistory)
            
            
            // 2. Filter Payment
            let paymentMatch: Bool
            switch selectedPayment {
            case .all: paymentMatch = true
            case .unpaid: paymentMatch = (project.status == true)
            case .paid: paymentMatch = (project.status == false)
            }
            
            // 3. Search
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
            
            // SEARCH
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.gray)
                TextField("Search project...", text: $searchText)
            }
            .padding(10).background(Color(.systemGray6)).cornerRadius(10).padding(.horizontal)
            
            // STAGE SEGMENTED (Ongoing vs History)
            Picker("Stage", selection: $selectedStage) {
                ForEach(ProjectStage.allCases, id: \.self) { stage in
                    Text(stage.rawValue).tag(stage)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            // PAYMENT FILTER CHIPS
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PaymentFilter.allCases, id: \.self) { filter in
                        Button(action: { withAnimation { selectedPayment = filter } }) {
                            Text(filter.rawValue)
                                .font(.subheadline).fontWeight(.medium)
                                .padding(.vertical, 8).padding(.horizontal, 16)
                                .background(selectedPayment == filter ? themeGreen : Color.clear)
                                .foregroundColor(selectedPayment == filter ? .white : .gray)
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(selectedFilterColor(filter), lineWidth: 1))
                                .cornerRadius(20)
                        }
                    }
                }.padding(.horizontal)
            }.padding(.bottom, 10)
            
            // LIST
            if projectVM.isLoading {
                Spacer(); ProgressView().tint(themeGreen); Spacer()
            } else if filteredProjects.isEmpty {
                Spacer()
                VStack(spacing: 10) {
                    Image(systemName: "tray").font(.system(size: 50)).foregroundColor(.gray.opacity(0.5))
                    Text("No projects found").foregroundColor(.gray)
                }
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(filteredProjects) { project in
                            NavigationLink(destination: DetailProjectView(project: project).environmentObject(projectVM)) {
                                ProjectCardView(project: project)
                                    .frame(maxWidth: .infinity).padding(.horizontal)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }.padding(.vertical)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear { projectVM.fetchProjects() }
    }
    
    func selectedFilterColor(_ filter: PaymentFilter) -> Color {
        return selectedPayment == filter ? themeGreen : Color.gray.opacity(0.3)
    }
}
