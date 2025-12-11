//
//  ProjectModel.swift
//  ALP_MobComp
//
//  Created by Stefanie Agahari on 10/12/25.
//

import Foundation
import FirebaseDatabase

// MARK: - PROJECT MODEL
struct ProjectModel: Codable, Identifiable {
    var id: String
    var title: String
    var description: String
    var client: String
    var clientEmail: String // Tambahan untuk kirim email
    var date: String
    var amount: String
    var status: Bool        // True = Unpaid, False = Paid
    var isCompleted: Bool   // True = Selesai (History), False = Ongoing
    var proofOfWork: String // URL/Nama File PDF
    var platformIcon: String
    
    init(id: String = UUID().uuidString, title: String, description: String, client: String, clientEmail: String = "", date: String, amount: String, status: Bool, isCompleted: Bool = false, proofOfWork: String = "", platformIcon: String) {
        self.id = id
        self.title = title
        self.description = description
        self.client = client
        self.clientEmail = clientEmail
        self.date = date
        self.amount = amount
        self.status = status
        self.isCompleted = isCompleted
        self.proofOfWork = proofOfWork
        self.platformIcon = platformIcon
    }
    
    init?(snapshot: DataSnapshot) {
        guard let value = snapshot.value as? [String: Any] else { return nil }
        self.id = snapshot.key
        self.title = value["title"] as? String ?? ""
        self.description = value["description"] as? String ?? ""
        self.client = value["client"] as? String ?? ""
        self.clientEmail = value["clientEmail"] as? String ?? ""
        self.date = value["date"] as? String ?? ""
        self.amount = value["amount"] as? String ?? ""
        self.status = value["status"] as? Bool ?? true
        self.isCompleted = value["isCompleted"] as? Bool ?? false
        self.proofOfWork = value["proofOfWork"] as? String ?? ""
        self.platformIcon = value["platformIcon"] as? String ?? "manual_icon"
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "title": title,
            "description": description,
            "client": client,
            "clientEmail": clientEmail,
            "date": date,
            "amount": amount,
            "status": status,
            "isCompleted": isCompleted,
            "proofOfWork": proofOfWork,
            "platformIcon": platformIcon
        ]
    }
}

// MARK: - TRANSACTION MODEL
struct Transaction: Identifiable, Codable {
    var id: String
    var projectId: String // 🔥 KUNCI: Untuk menghubungkan dengan Project agar bisa dihapus
    var title: String
    var date: String
    var status: String
    var invoiceNumber: String
    var platformIcon: String
    
    init(id: String = UUID().uuidString, projectId: String, title: String, date: String, status: String, invoiceNumber: String, platformIcon: String) {
        self.id = id
        self.projectId = projectId
        self.title = title
        self.date = date
        self.status = status
        self.invoiceNumber = invoiceNumber
        self.platformIcon = platformIcon
    }
    
    init?(snapshot: DataSnapshot) {
        guard let value = snapshot.value as? [String: Any] else { return nil }
        self.id = snapshot.key
        self.projectId = value["projectId"] as? String ?? ""
        self.title = value["title"] as? String ?? ""
        self.date = value["date"] as? String ?? ""
        self.status = value["status"] as? String ?? "Completed"
        self.invoiceNumber = value["invoiceNumber"] as? String ?? "-"
        self.platformIcon = value["platformIcon"] as? String ?? "manual_icon"
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "projectId": projectId,
            "title": title,
            "date": date,
            "status": status,
            "invoiceNumber": invoiceNumber,
            "platformIcon": platformIcon
        ]
    }
}
