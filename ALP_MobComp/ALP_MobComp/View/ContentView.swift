import SwiftUI

struct ContentView: View {
    // Inisialisasi AuthViewModel di sini
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab: Tab = .dashboard
    
    var body: some View {
        // HAPUS GROUP, langsung gunakan if-else
        if authVM.isLoggedIn {
            // JIKA LOGIN BERHASIL -> Tampilkan Dashboard
            VStack(spacing: 0) {
                switch selectedTab {
                case .dashboard:
                    DashboardView()
                case .project:
                    ProjectView()
                case .report:
                    ReportView()
                case .settings:
                    // SettingsView sekarang akan terdeteksi jika file SettingsView.swift sudah diperbaiki
                    SettingsView()
                        .environmentObject(authVM) // Inject agar bisa logout
                }
                
                Spacer()
                
                // Custom Tab Bar
                NavigationBar(selectedTab: $selectedTab)
                    .frame(maxWidth: .infinity)
            }
            .edgesIgnoringSafeArea(.bottom)
            
        } else {
            // JIKA BELUM LOGIN -> Tampilkan Welcome/Login
            NavigationStack {
                WelcomeView()
            }
            .environmentObject(authVM) // Inject ke child views (Login/SignUp)
        }
    }
}

// Enum Tab (Pastikan ini ada)
enum Tab {
    case dashboard
    case project
    case report
    case settings
}

#Preview {
    ContentView()
}
