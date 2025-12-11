//
//  DetailProjectView.swift
//  ALP_MobComp
//
//  Created by student on 28/11/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct DetailProjectView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var projectVM: ProjectViewModel
    
    // Gunakan @State agar UI bisa update realtime saat tombol ditekan
    @State var project: ProjectModel
    
    // --- STATE MODAL & ALERT ---
    @State private var showFileImporter = false
    @State private var uploadedFileName: String = ""
    
    @State private var showCompleteAlert = false // Alert untuk Mark as Done
    @State private var showPaymentAlert = false  // Alert untuk Payment (Paid/Unpaid)
    @State private var showEmailAlert = false
    
    let themeGreen = Color(red: 0.15, green: 0.45, blue: 0.25)
    let bgGray = Color(uiColor: .systemGroupedBackground)
    
    var body: some View {
        ZStack {
            bgGray.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - HEADER
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left").font(.title2).fontWeight(.semibold).foregroundColor(.white)
                            .padding(10).background(Color.white.opacity(0.2)).clipShape(Circle())
                    }
                    Spacer()
                    Text("Project Details").font(.headline).foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.left").opacity(0).frame(width: 40)
                }
                .padding(.horizontal).padding(.bottom, 20).padding(.top, 60)
                .background(themeGreen)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        
                        // MARK: - 1. STATUS CARD (SUMMARY)
                        VStack(spacing: 15) {
                            Text("Total Amount").font(.subheadline).foregroundColor(.gray)
                            Text(project.amount).font(.system(size: 32, weight: .bold)).foregroundColor(themeGreen)
                            
                            HStack {
                                // Badge Payment (Paid / Unpaid)
                                HStack {
                                    Image(systemName: project.status ? "hourglass" : "checkmark.seal.fill")
                                    Text(project.status ? "Unpaid" : "Paid").fontWeight(.semibold)
                                }
                                .padding(.vertical, 8).padding(.horizontal, 12)
                                .background(project.status ? Color.orange.opacity(0.15) : Color.green.opacity(0.15))
                                .foregroundColor(project.status ? .orange : .green).cornerRadius(10)
                                
                                // Badge Stage (Ongoing / History)
                                HStack {
                                    Image(systemName: project.isCompleted ? "flag.checkered" : "hammer.fill")
                                    Text(project.isCompleted ? "History" : "Ongoing").fontWeight(.semibold)
                                }
                                .padding(.vertical, 8).padding(.horizontal, 12)
                                .background(project.isCompleted ? Color.gray.opacity(0.2) : Color.blue.opacity(0.15))
                                .foregroundColor(project.isCompleted ? .gray : .blue).cornerRadius(10)
                            }
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 30)
                        .background(Color.white).cornerRadius(20).shadow(radius: 5).padding(.top, -20)
                        
                        // MARK: - 2. PAYMENT ACTION (DENGAN KONFIRMASI)
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Payment Action").font(.headline).foregroundColor(.gray)
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Payment Status").font(.subheadline).fontWeight(.semibold)
                                    Text(project.status ? "Waiting for client payment" : "Payment verified & received")
                                        .font(.caption).foregroundColor(.gray)
                                }
                                Spacer()
                                
                                // TOMBOL MUNCULKAN ALERT PAY
                                Button(action: {
                                    showPaymentAlert = true // Trigger Alert
                                }) {
                                    Text(project.status ? "Mark as Paid" : "Mark as Unpaid")
                                        .font(.caption).fontWeight(.bold).padding(.vertical, 8).padding(.horizontal, 16)
                                        .background(project.status ? themeGreen : Color.gray).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                            .padding().background(Color.white).cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        // MARK: - 3. DELIVERABLES (PDF)
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Deliverables & Report").font(.headline).foregroundColor(.gray)
                            VStack(alignment: .leading, spacing: 12) {
                                Button(action: { showFileImporter = true }) {
                                    HStack {
                                        Image(systemName: "doc.text.fill").foregroundColor(project.proofOfWork.isEmpty ? .gray : .red)
                                        Text(project.proofOfWork.isEmpty ? (uploadedFileName.isEmpty ? "Upload PDF Report" : uploadedFileName) : project.proofOfWork)
                                            .foregroundColor(.black)
                                        Spacer()
                                        Image(systemName: "arrow.up.circle").foregroundColor(.blue)
                                    }
                                    .padding().background(Color.gray.opacity(0.05)).cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                if !project.proofOfWork.isEmpty || !uploadedFileName.isEmpty {
                                    Button(action: { showEmailAlert = true }) {
                                        HStack { Image(systemName: "envelope.fill"); Text("Send Report via Email") }
                                        .font(.caption).fontWeight(.bold).padding(8).background(themeGreen.opacity(0.1)).foregroundColor(themeGreen).cornerRadius(8)
                                    }
                                }
                            }.padding().background(Color.white).cornerRadius(12)
                        }.padding(.horizontal)
                        
                        // MARK: - 4. INFO
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Project Information").font(.headline).foregroundColor(.gray)
                            VStack(alignment: .leading, spacing: 0) {
                                infoRow(icon: "doc.text.fill", title: "Project Name", value: project.title)
                                Divider().padding(.leading, 40)
                                infoRow(icon: "person.fill", title: "Client Name", value: project.client)
                                Divider().padding(.leading, 40)
                                infoRow(icon: "envelope.fill", title: "Client Email", value: project.clientEmail.isEmpty ? "-" : project.clientEmail)
                                Divider().padding(.leading, 40)
                                infoRow(icon: "calendar", title: "Start Date", value: project.date)
                            }
                            .background(Color.white).cornerRadius(16)
                        }.padding(.horizontal)
                        
                        // MARK: - 5. COMPLETION ACTION
                        // Logika: Tombol Complete hanya muncul kalau project belum selesai
                        if !project.isCompleted {
                            Button(action: { showCompleteAlert = true }) {
                                HStack { Image(systemName: "checkmark.circle.fill"); Text("Mark Project as Completed") }
                                .font(.headline).fontWeight(.bold).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                                .background(Color.blue).cornerRadius(16).shadow(radius: 5, x: 0, y: 5)
                            }.padding(.horizontal).padding(.top, 20)
                        } else {
                            Text("This project is in History.").font(.caption).foregroundColor(.gray).padding(.top, 20)
                        }
                        
                        Spacer().frame(height: 40)
                    }
                }
            }
        }
        .ignoresSafeArea()
        .navigationBarHidden(true)
        
        // --- MODAL & ALERTS ---
        
        // 1. File Importer
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url):
                uploadedFileName = url.lastPathComponent
                project.proofOfWork = uploadedFileName
                projectVM.completeProject(projectID: project.id, fileName: uploadedFileName)
            case .failure(let error): print(error.localizedDescription)
            }
        }
        
        // 2. Alert Email
        .alert("Report Sent", isPresented: $showEmailAlert) {
            Button("OK", role: .cancel) { }
        } message: { Text("The report has been sent to \(project.clientEmail).") }
        
        // 3. ALERT KONFIRMASI PAYMENT (Sesuai Request)
        .alert(project.status ? "Mark as Paid?" : "Mark as Unpaid?", isPresented: $showPaymentAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Yes, Change Status", role: .none) {
                confirmPaymentToggle() // Panggil fungsi eksekusi
            }
        } message: {
            if project.status {
                // Pesan saat mau mengubah jadi Paid
                Text("This will mark the project as PAID and create a transaction record. Are you sure payment has been received?")
            } else {
                // Pesan saat mau mengubah jadi Unpaid
                Text("This will revert the status to UNPAID and remove the transaction record.")
            }
        }
        
        // 4. Alert Completion
        .alert("Complete Project?", isPresented: $showCompleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Yes, Complete", role: .none) { completeProjectAction() }
        } message: {
            // Logic Pesan Pintar
            if project.status == true { // Masih Unpaid
                Text("Warning: This project is still UNPAID. It will remain in 'Ongoing' list until you mark it as Paid.")
            } else {
                Text("Project is Paid & Done. It will be moved to History.")
            }
        }
    }
    
    // MARK: - LOGIC FUNCTIONS
    
    // Fungsi Eksekusi Payment (Dipanggil setelah klik YES di Alert)
    func confirmPaymentToggle() {
        // 1. Animasi Lokal agar UI berubah instan
        withAnimation {
            project.status.toggle()
        }
        
        // 2. Panggil ViewModel
        if project.status == false {
            // User baru saja mengubah jadi Paid (False = Paid)
            projectVM.markAsPaid(project: project)
        } else {
            // User mengubah jadi Unpaid
            projectVM.markAsUnpaid(projectID: project.id)
        }
        
        // 3. TIDAK ADA DISMISS DISINI -> Halaman tetap terbuka
    }
    
    func completeProjectAction() {
        withAnimation { project.isCompleted = true }
        projectVM.toggleProjectCompletion(project: project)
        dismiss() // HANYA DISMISS SAAT COMPLETE
    }
    
    @ViewBuilder
    func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon).font(.system(size: 18)).foregroundColor(themeGreen).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundColor(.gray)
                Text(value).font(.subheadline).fontWeight(.medium).foregroundColor(.black)
            }
            Spacer()
        }.padding(16)
    }
}
