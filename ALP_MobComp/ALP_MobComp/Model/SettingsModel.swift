import Foundation

// MARK: - Models

struct EmailTemplate: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var subject: String
    var body: String
    
    // Helper untuk simpan ke Firebase
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "name": name,
            "subject": subject,
            "body": body
        ]
    }
}

struct PlatformIntegration: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var status: String // "Connected"
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "name": name,
            "status": status
        ]
    }
}

struct InvoiceBusinessSettings: Codable {
    var businessName: String = ""
    var businessEmail: String = ""
    var businessPhone: String = ""
    
    func toDictionary() -> [String: Any] {
        return [
            "businessName": businessName,
            "businessEmail": businessEmail,
            "businessPhone": businessPhone
        ]
    }
}
