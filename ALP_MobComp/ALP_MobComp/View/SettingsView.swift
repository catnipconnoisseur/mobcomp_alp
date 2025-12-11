import SwiftUI

struct SettingsView: View {
    // 1. INJECT VIEW MODELS
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var viewModel = SettingsViewModel()
    @Environment(\.dismiss) var dismiss
    
    // State Lokal untuk UI
    @State private var showAddPlatformModal = false
    @State private var visibleCount = 3
    @State private var selectedTemplateForView: EmailTemplate? = nil
    
    // State untuk Alert Hapus
    @State private var showDeleteAlert = false
    @State private var platformToDeleteID: String? = nil
    
    // List Platform Tersedia (Hardcoded untuk pilihan)
    let availablePlatformsOption = [
        "Upwork", "Fiverr", "Sribulancer", "Freelancer", "PeoplePerHour",
        "Toptal", "Guru", "Projects.co.id", "LinkedIn", "Glints"
    ]

    var body: some View {
        ZStack {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // 1. Header Profile
                        headerProfileView
                        
                        // 2. Platform Integration
                        platformIntegrationView
                        
                        // 3. Template Email
                        templateEmailView
                        
                        // 4. Invoice Settings
                        invoiceSettingsView
                        
                        // 5. Logout
                        logoutButtonView
                        
                        Spacer().frame(height: 80)
                    }
                }
            }

            // ===== MODAL ADD PLATFORM =====
            if showAddPlatformModal {
                Color.black.opacity(0.4).ignoresSafeArea()
                    .onTapGesture { withAnimation { showAddPlatformModal = false } }
                
                AddPlatformFloatingModal(
                    showModal: $showAddPlatformModal,
                    allOptions: availablePlatformsOption,
                    connectedPlatforms: viewModel.platforms, // Kirim data yang sudah connect
                    onAdd: { platformName in
                        viewModel.addPlatform(name: platformName)
                    }
                )
                .transition(.scale.combined(with: .opacity)).zIndex(1)
            }
            
            // ===== MODAL VIEW TEMPLATE =====
            if let template = selectedTemplateForView {
                Color.black.opacity(0.4).ignoresSafeArea()
                    .onTapGesture { withAnimation { selectedTemplateForView = nil } }
                
                ViewTemplateModal(template: template, onClose: {
                    withAnimation { selectedTemplateForView = nil }
                })
                .transition(.scale.combined(with: .opacity)).zIndex(2)
            }
        }
        // ===== ALERT KONFIRMASI HAPUS =====
        .alert("Disconnect Platform?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Disconnect", role: .destructive) {
                if let id = platformToDeleteID {
                    viewModel.removePlatform(id: id)
                }
            }
        } message: {
            Text("Are you sure you want to remove this integration? You can reconnect it later.")
        }
        .onAppear {
            // Refresh data saat Settings dibuka kembali
            viewModel.fetchData()
        }
    }
    
    // MARK: - SUBVIEWS
    
    var headerProfileView: some View {
        VStack {
            HStack {
                Text("Settings")
                    .font(.largeTitle).fontWeight(.bold)
                    .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                    .padding(.top)
                Spacer()
            }
            
            Image(systemName: "pawprint.circle.fill")
                .resizable().frame(width: 80, height: 80).foregroundColor(.brown)

            Text(authVM.currentUser?.fullName ?? "User")
                .font(.title2).fontWeight(.semibold)

            Text(authVM.currentUser?.email ?? "No Email")
                .font(.subheadline).foregroundColor(.black.opacity(0.6))

            // Link ke EditProfileView (Pastikan file EditProfileView.swift sudah ada)
            NavigationLink(destination: EditProfileView()) {
                Text("Edit Profile")
                    .font(.subheadline).fontWeight(.semibold)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(Color(red: 0.15, green: 0.45, blue: 0.25))
                    .cornerRadius(20).foregroundColor(.white)
            }
        }
        .padding(.horizontal)
    }
    
    var platformIntegrationView: some View {
            settingsCard(title: "Platform Integrations") {
                
                // 1. Cek Apakah Data Kosong
                if viewModel.platforms.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "network.slash")
                            .font(.system(size: 40)).foregroundColor(.gray.opacity(0.5))
                        Text("No Platforms Connected").font(.headline).foregroundColor(.gray)
                        Text("Integrate with Upwork, Fiverr, etc.")
                            .font(.caption).foregroundColor(.gray.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 20)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.gray.opacity(0.05)))
                    
                } else {
                    
                    // 2. List Platform (Sesuai Visible Count)
                    // Filter dulu platform yang statusnya Connected (opsional, jika ingin menampilkan semua hapus filter ini)
                    let listToShow = viewModel.platforms // Atau viewModel.platforms.filter { $0.status == "Connected" }
                    
                    ForEach(listToShow.prefix(visibleCount)) { item in
                        PlatformRowView(platform: item.name, status: item.status, onDelete: {
                            platformToDeleteID = item.id
                            showDeleteAlert = true
                        })
                    }
                    
                    // 3. Logic Tombol Pagination (Show More / Show Less)
                    if listToShow.count > 3 {
                        HStack {
                            // TOMBOL SHOW MORE
                            // Muncul jika jumlah yang tampil BELUM SEMUA
                            if visibleCount < listToShow.count {
                                Button("Show more...") {
                                    withAnimation {
                                        // Tambah 3, tapi jangan lebih dari total data
                                        visibleCount = min(visibleCount + 3, listToShow.count)
                                    }
                                }
                                .foregroundColor(.gray)
                            }

                            Spacer()

                            // TOMBOL SHOW LESS
                            // Muncul jika jumlah yang tampil LEBIH DARI 3
                            if visibleCount > 3 {
                                Button("Show less") {
                                    withAnimation {
                                        // LOGIKA SNAP MUNDUR:
                                        // Jika sisa bagi tidak 0 (misal 7), bulatkan ke bawah (jadi 6)
                                        // Jika habis dibagi 3 (misal 6), kurangi 3 (jadi 3)
                                        if visibleCount % 3 != 0 {
                                            visibleCount = (visibleCount / 3) * 3
                                        } else {
                                            visibleCount -= 3
                                        }
                                    }
                                }
                                .foregroundColor(.red)
                            }
                        }
                        .padding(.top, 4)
                    }
                }

                // Tombol Add Platform
                Button("Add Platform Integrations") {
                    withAnimation(.easeInOut) { showAddPlatformModal = true }
                }
                .font(.subheadline).fontWeight(.semibold)
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(Color(red: 0.15, green: 0.45, blue: 0.25))
                .cornerRadius(20).foregroundColor(.white)
            }
        }
    
    var templateEmailView: some View {
        settingsCard(title: "Template Email") {
            ForEach(viewModel.emailTemplates) { template in
                TemplateRowView(template: template, onView: {
                    withAnimation { selectedTemplateForView = template }
                })
            }
            
            NavigationLink(destination: EditTemplateView(templates: $viewModel.emailTemplates, onSave: {
                viewModel.saveTemplates(viewModel.emailTemplates)
            })) {
                Text("Edit Templates")
                    .font(.subheadline).fontWeight(.semibold)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(Color(red: 0.15, green: 0.45, blue: 0.25))
                    .cornerRadius(20).foregroundColor(.white)
            }
        }
    }
    
    var invoiceSettingsView: some View {
        settingsCard(title: "Invoice Settings") {
            HStack {
                VStack(alignment: .leading) {
                    Text("Logo Photo").font(.subheadline).fontWeight(.semibold)
                }
                Spacer()
                Circle().stroke(.gray, lineWidth: 1).frame(width: 70, height: 70).overlay(
                    Image(systemName: "photo.badge.plus").font(.title).foregroundColor(.gray)
                )
            }
            
            inputField(title: "Business Name", value: viewModel.invoiceSettings.businessName.isEmpty ? "Not Set" : viewModel.invoiceSettings.businessName)
            inputField(title: "Business Email", value: viewModel.invoiceSettings.businessEmail.isEmpty ? "Not Set" : viewModel.invoiceSettings.businessEmail)
            inputField(title: "Contact Number", value: viewModel.invoiceSettings.businessPhone.isEmpty ? "Not Set" : viewModel.invoiceSettings.businessPhone)
            
            NavigationLink(destination: EditInvoiceView(
                name: $viewModel.invoiceSettings.businessName,
                email: $viewModel.invoiceSettings.businessEmail,
                phone: $viewModel.invoiceSettings.businessPhone,
                onSave: {
                    viewModel.saveInvoiceSettings(
                        name: viewModel.invoiceSettings.businessName,
                        email: viewModel.invoiceSettings.businessEmail,
                        phone: viewModel.invoiceSettings.businessPhone
                    )
                }
            )) {
                Text("Edit Invoice")
                    .font(.subheadline).fontWeight(.semibold)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(Color(red: 0.15, green: 0.45, blue: 0.25))
                    .cornerRadius(20).foregroundColor(.white)
            }
        }
    }
    
    var logoutButtonView: some View {
        Button(action: {
            authVM.signOut()
            dismiss()
        }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Log Out")
            }
            .fontWeight(.bold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red.opacity(0.8))
            .cornerRadius(12)
        }
        .padding(.horizontal)
    }
}

// MARK: - COMPONENTS & MODALS

// 1. Platform Row
struct PlatformRowView: View {
    var platform: String
    var status: String
    var onDelete: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                Image(systemName: "star.circle.fill")
                    .resizable().frame(width: 40, height: 40).foregroundColor(.gray).padding(.trailing, 10)
                Text(platform)
                Spacer()
                Text(status)
                    .font(.caption).padding(.vertical, 6).padding(.horizontal, 8)
                    .background(Color(red: 0.15, green: 0.45, blue: 0.25)).cornerRadius(8).foregroundColor(.white)
                
                Button(action: onDelete) {
                    Image(systemName: "trash").foregroundColor(.red).padding(.leading, 8)
                }
            }
            .padding(.vertical, 6)
            Divider()
        }
    }
}

// 2. Add Platform Modal (REVISI LOGIKA CONNECTED & FILTER)
struct AddPlatformFloatingModal: View {
    @Binding var showModal: Bool
    let allOptions: [String]
    let connectedPlatforms: [PlatformIntegration] // Data platform yg sudah connect
    var onAdd: (String) -> Void
    
    @State private var searchText = ""
    @State private var filterMode = 0 // 0 = All, 1 = Connected
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Integrations").font(.title3).fontWeight(.bold)
                Spacer()
                Button { withAnimation { showModal = false } } label: {
                    Image(systemName: "xmark").foregroundColor(.gray).padding(6)
                }
            }
            
            // Search
            TextField("Search platform...", text: $searchText)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
            
            // Filter Segmented
            Picker("Filter", selection: $filterMode) {
                Text("All").tag(0)
                Text("Connected").tag(1)
            }
            .pickerStyle(.segmented)
            
            // List Platform
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if filterMode == 0 {
                        // MODE: ALL (Tampilkan semua opsi, tapi cek statusnya)
                        ForEach(filteredAllOptions, id: \.self) { name in
                            let isConnected = connectedPlatforms.contains(where: { $0.name == name })
                            platformRow(name: name, isConnected: isConnected)
                        }
                    } else {
                        // MODE: CONNECTED (Tampilkan hanya yang sudah connect)
                        if filteredConnected.isEmpty {
                            Text("No connected platforms found.").font(.caption).foregroundColor(.gray).padding()
                        } else {
                            ForEach(filteredConnected) { platform in
                                platformRow(name: platform.name, isConnected: true)
                            }
                        }
                    }
                }
            }.frame(maxHeight: 250)
        }
        .padding(20).background(RoundedRectangle(cornerRadius: 20).fill(Color.white)).padding(.horizontal, 24)
    }
    
    // Helpers Filter
    var filteredAllOptions: [String] {
        if searchText.isEmpty { return allOptions }
        return allOptions.filter { $0.lowercased().contains(searchText.lowercased()) }
    }
    
    var filteredConnected: [PlatformIntegration] {
        let list = connectedPlatforms
        if searchText.isEmpty { return list }
        return list.filter { $0.name.lowercased().contains(searchText.lowercased()) }
    }
    
    // Custom Row untuk Modal
    @ViewBuilder
    func platformRow(name: String, isConnected: Bool) -> some View {
        HStack {
            Text(name)
            Spacer()
            
            if isConnected {
                // Jika sudah connect, tombol mati / status Connected
                Text("Connected")
                    .font(.caption).fontWeight(.bold)
                    .padding(6)
                    .background(Color.green.opacity(0.1))
                    .foregroundColor(.green)
                    .cornerRadius(6)
            } else {
                // Jika belum, tombol Connect aktif
                Button("Connect") {
                    onAdd(name)
                }
                .font(.caption).padding(6)
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(6)
            }
        }
        Divider()
    }
}

// 3. Template Row
struct TemplateRowView: View {
    var template: EmailTemplate
    var onView: () -> Void
    
    var body: some View {
        HStack {
            Text(template.name)
            Spacer()
            Button("View") { onView() }
                .font(.caption).padding(.vertical, 6).padding(.horizontal, 8)
                .background(Color(red: 0.15, green: 0.45, blue: 0.25)).cornerRadius(8).foregroundColor(.white)
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.1)))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.5), lineWidth: 1))
    }
}

// 4. View Template Modal
struct ViewTemplateModal: View {
    var template: EmailTemplate
    var onClose: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("View Template").font(.title2).fontWeight(.bold)
                    .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark").foregroundColor(.gray).font(.title3)
                }
            }
            Divider()
            Text("Subject: \(template.subject)").font(.headline)
            ScrollView {
                Text(template.body).font(.body).padding(.top, 5)
            }.frame(maxHeight: 300)
            
            Button(action: onClose) {
                Text("Close").fontWeight(.semibold).frame(maxWidth: .infinity).padding()
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(red: 0.15, green: 0.45, blue: 0.25), lineWidth: 1))
                    .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
            }
        }
        .padding(24).background(Color.white).cornerRadius(20).shadow(radius: 10).padding(.horizontal, 20)
    }
}

// MARK: - EDIT SCREENS

struct EditInvoiceView: View {
    @Binding var name: String
    @Binding var email: String
    @Binding var phone: String
    var onSave: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var signatureOption = 0
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Business Information").font(.headline)
                    inputGroup(title: "Business Name", text: $name)
                    inputGroup(title: "Business Email", text: $email)
                    inputGroup(title: "Contact Number", text: $phone)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Signature").font(.headline)
                    Picker("Sig", selection: $signatureOption) {
                        Text("Upload").tag(0)
                        Text("Draw").tag(1)
                    }.pickerStyle(.segmented)
                    
                    RoundedRectangle(cornerRadius: 12).stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                        .foregroundColor(.gray).frame(height: 80)
                        .overlay(Text(signatureOption == 0 ? "Upload Signature" : "Canvas Area").font(.caption).foregroundColor(.gray))
                }
                
                Spacer(minLength: 20)
                
                Button(action: {
                    onSave()
                    dismiss()
                }) {
                    Text("Save Settings").font(.headline).fontWeight(.bold).foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding()
                        .background(Color(red: 0.15, green: 0.45, blue: 0.25)).cornerRadius(12)
                }
            }.padding(20)
        }
        .navigationTitle("Edit Invoice")
    }
    
    func inputGroup(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundColor(.gray)
            TextField("Enter \(title)", text: text).padding(10)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.4), lineWidth: 1))
        }
    }
}

struct EditTemplateView: View {
    @Binding var templates: [EmailTemplate]
    var onSave: () -> Void
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedTemplateID: String
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    let variables = ["{CLIENT_NAME}", "{PROJECT_NAME}", "{AMOUNT}", "{CURRENCY}", "{DUE_DATE}", "{INVOICE_NUMBER}"]
    
    init(templates: Binding<[EmailTemplate]>, onSave: @escaping () -> Void) {
        _templates = templates
        self.onSave = onSave
        _selectedTemplateID = State(initialValue: templates.wrappedValue.first?.id ?? "")
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Template Name").font(.subheadline).fontWeight(.semibold)
                    Menu {
                        Picker("Select", selection: $selectedTemplateID) {
                            ForEach(templates) { t in Text(t.name).tag(t.id) }
                        }
                    } label: {
                        HStack {
                            Text(templates.first(where: { $0.id == selectedTemplateID })?.name ?? "Select")
                            Spacer(); Image(systemName: "chevron.down")
                        }
                        .padding().background(Color.white).cornerRadius(10)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3)))
                    }
                }
                
                if let index = templates.firstIndex(where: { $0.id == selectedTemplateID }) {
                    VStack(alignment: .leading) {
                        Text("Subject").fontWeight(.semibold)
                        TextField("", text: $templates[index].subject).padding().background(Color.white).cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3)))
                    }
                    VStack(alignment: .leading) {
                        Text("Body").fontWeight(.semibold)
                        TextEditor(text: $templates[index].body).frame(height: 200).padding(4).background(Color.white).cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3)))
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(variables, id: \.self) { v in
                                Text(v).font(.caption).padding(6).background(Color.gray.opacity(0.1)).cornerRadius(4)
                            }
                        }
                    }
                    Button(action: { onSave(); dismiss() }) {
                        Text("Save Changes").fontWeight(.bold).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                            .background(Color(red: 0.15, green: 0.45, blue: 0.25)).cornerRadius(15)
                    }
                }
            }.padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Edit Template")
    }
}

// MARK: - HELPERS GLOBAL
@ViewBuilder
func settingsCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 20) {
        Text(title).font(.title2).fontWeight(.semibold)
        content()
    }
    .padding().background(Color.white).cornerRadius(12)
    .shadow(color: .gray.opacity(0.5), radius: 3, x: 0, y: 3).padding(.horizontal)
}

@ViewBuilder
func inputField(title: String, value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
        Text(title).font(.subheadline).fontWeight(.semibold)
        TextField("", text: .constant(value)).disabled(true)
            .padding(10).background(RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.1)))
    }
}

#Preview {
    SettingsView().environmentObject(AuthViewModel())
}
