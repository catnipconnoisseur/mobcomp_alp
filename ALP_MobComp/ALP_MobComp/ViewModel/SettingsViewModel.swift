import Foundation
import SwiftUI
import FirebaseDatabase
import FirebaseAuth

class SettingsViewModel: ObservableObject {
    @Published var emailTemplates: [EmailTemplate] = []
    @Published var platforms: [PlatformIntegration] = []
    @Published var invoiceSettings: InvoiceBusinessSettings = InvoiceBusinessSettings()
    
    @Published var isLoading = false
    
    private let dbRef = Database.database().reference()
    private var userId: String? {
        return Auth.auth().currentUser?.uid
    }
    
    init() {
        fetchData()
    }
    
    // MARK: - FETCH DATA
    func fetchData() {
        guard let uid = userId else { return }
        isLoading = true
        
        let userRef = dbRef.child("users").child(uid)
        
        // 1. Ambil Invoice Settings (Profile Bisnis)
        userRef.child("invoiceSettings").observeSingleEvent(of: .value) { snapshot in
            if let value = snapshot.value as? [String: Any] {
                DispatchQueue.main.async {
                    self.invoiceSettings = InvoiceBusinessSettings(
                        businessName: value["businessName"] as? String ?? "",
                        businessEmail: value["businessEmail"] as? String ?? "",
                        businessPhone: value["businessPhone"] as? String ?? ""
                    )
                }
            }
        }
        
        // 2. Ambil Platform Integrations
        userRef.child("platforms").observe(.value) { snapshot in
            var loadedPlatforms: [PlatformIntegration] = []
            for child in snapshot.children {
                if let childSnap = child as? DataSnapshot,
                   let dict = childSnap.value as? [String: Any] {
                    let platform = PlatformIntegration(
                        id: dict["id"] as? String ?? UUID().uuidString,
                        name: dict["name"] as? String ?? "",
                        status: dict["status"] as? String ?? "Connected"
                    )
                    loadedPlatforms.append(platform)
                }
            }
            DispatchQueue.main.async {
                self.platforms = loadedPlatforms
            }
        }
        
        // 3. Ambil Templates (Jika kosong, load default)
        userRef.child("templates").observeSingleEvent(of: .value) { snapshot in
            if snapshot.exists() {
                var loadedTemplates: [EmailTemplate] = []
                for child in snapshot.children {
                    if let childSnap = child as? DataSnapshot,
                       let dict = childSnap.value as? [String: Any] {
                        let tmpl = EmailTemplate(
                            id: dict["id"] as? String ?? UUID().uuidString,
                            name: dict["name"] as? String ?? "",
                            subject: dict["subject"] as? String ?? "",
                            body: dict["body"] as? String ?? ""
                        )
                        loadedTemplates.append(tmpl)
                    }
                }
                DispatchQueue.main.async {
                    self.emailTemplates = loadedTemplates
                    self.isLoading = false
                }
            } else {
                // Jika belum ada di database, load Default
                self.loadDefaultTemplates()
            }
        }
    }
    
    // MARK: - DEFAULT DATA
    func loadDefaultTemplates() {
        let defaults = [
            EmailTemplate(name: "Payment Reminder", subject: "Payment Reminder for {PROJECT_NAME}", body: """
            Hello {CLIENT_NAME},
            
            This is a friendly reminder regarding the payment for {PROJECT_NAME}.
            Total Amount: {CURRENCY} {AMOUNT}
            Due Date: {DUE_DATE}
            
            Please let me know if you have any questions.
            
            Best regards,
            {FREELANCER_NAME}
            """),
            EmailTemplate(name: "Send Invoice", subject: "Invoice #{INVOICE_NUMBER} for {PROJECT_NAME}", body: """
            Hi {CLIENT_NAME},
            
            Please find attached the invoice for {PROJECT_NAME}.
            
            Invoice Details:
            - Number: {INVOICE_NUMBER}
            - Amount: {CURRENCY} {AMOUNT}
            - Due Date: {DUE_DATE}
            
            Thank you for your business!
            
            Warm regards,
            {FREELANCER_NAME}
            """)
        ]
        
        DispatchQueue.main.async {
            self.emailTemplates = defaults
            self.isLoading = false
        }
        // Opsional: Langsung simpan default ini ke database agar user punya base data
        // saveTemplates(defaults)
    }
    
    // MARK: - SAVE FUNCTIONS
    
    func saveInvoiceSettings(name: String, email: String, phone: String) {
        guard let uid = userId else { return }
        let settings = InvoiceBusinessSettings(businessName: name, businessEmail: email, businessPhone: phone)
        
        // Update Local
        self.invoiceSettings = settings
        
        // Update Firebase
        dbRef.child("users").child(uid).child("invoiceSettings").setValue(settings.toDictionary())
    }
    
    func addPlatform(name: String) {
        guard let uid = userId else { return }
        
        // Cek duplikasi agar tidak double
        if platforms.contains(where: { $0.name == name }) { return }
        
        let newPlatform = PlatformIntegration(name: name, status: "Connected")
        
        // Simpan ke Firebase (Gunakan ID sebagai key)
        dbRef.child("users").child(uid).child("platforms").child(newPlatform.id).setValue(newPlatform.toDictionary())
    }
    
    func removePlatform(id: String) {
        guard let uid = userId else { return }
        dbRef.child("users").child(uid).child("platforms").child(id).removeValue()
    }
    
    func saveTemplates(_ templates: [EmailTemplate]) {
        guard let uid = userId else { return }
        
        for template in templates {
            dbRef.child("users").child(uid).child("templates").child(template.id).setValue(template.toDictionary())
        }
    }
}
