import Foundation
import FirebaseDatabase

struct UserModel: Codable, Identifiable {
    var id: String
    var fullName: String
    var email: String
    var businessName: String
    var phoneNumber: String
    var joinedDate: String
    // Tambahan Field Bank
    var bankName: String
    var bankNumber: String
    
    init(id: String = "", fullName: String, email: String, businessName: String = "", phoneNumber: String = "", joinedDate: String = "", bankName: String = "", bankNumber: String = "") {
        self.id = id
        self.fullName = fullName
        self.email = email
        self.businessName = businessName
        self.phoneNumber = phoneNumber
        self.joinedDate = joinedDate
        self.bankName = bankName
        self.bankNumber = bankNumber
    }
    
    init?(snapshot: DataSnapshot) {
        guard let value = snapshot.value as? [String: Any] else { return nil }
        
        self.id = snapshot.key
        self.fullName = value["fullName"] as? String ?? ""
        self.email = value["email"] as? String ?? ""
        self.businessName = value["businessName"] as? String ?? ""
        self.phoneNumber = value["phoneNumber"] as? String ?? ""
        self.joinedDate = value["joinedDate"] as? String ?? ""
        self.bankName = value["bankName"] as? String ?? ""
        self.bankNumber = value["bankNumber"] as? String ?? ""
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "fullName": fullName,
            "email": email,
            "businessName": businessName,
            "phoneNumber": phoneNumber,
            "joinedDate": joinedDate,
            "bankName": bankName,
            "bankNumber": bankNumber
        ]
    }
}
