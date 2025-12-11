import Foundation
import FirebaseDatabase
import FirebaseAuth

class ProjectViewModel: ObservableObject {
    @Published var projects: [ProjectModel] = []
    @Published var transactions: [Transaction] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let dbRef = Database.database().reference()
    
    private var userId: String? {
        return Auth.auth().currentUser?.uid
    }
    
    init() {
        fetchProjects()
        fetchTransactions()
    }
    
    // MARK: - 1. FETCH DATA
    func fetchProjects() {
        guard let uid = userId else { return }
        isLoading = true
        
        dbRef.child("users").child(uid).child("projects").observe(.value) { snapshot in
            var loadedProjects: [ProjectModel] = []
            for child in snapshot.children {
                if let snapshot = child as? DataSnapshot,
                   let project = ProjectModel(snapshot: snapshot) {
                    loadedProjects.append(project)
                }
            }
            DispatchQueue.main.async {
                self.projects = loadedProjects.reversed()
                self.isLoading = false
            }
        }
    }
    
    func fetchTransactions() {
        guard let uid = userId else { return }
        dbRef.child("users").child(uid).child("transactions").observe(.value) { snapshot in
            var loadedTransactions: [Transaction] = []
            for child in snapshot.children {
                if let snapshot = child as? DataSnapshot,
                   let transaction = Transaction(snapshot: snapshot) {
                    loadedTransactions.append(transaction)
                }
            }
            DispatchQueue.main.async {
                self.transactions = loadedTransactions.reversed()
            }
        }
    }
    
    // MARK: - 2. ADD PROJECT
    func addProject(title: String, client: String, email: String, phone: String, description: String, price: String) {
        guard let uid = userId else { return }
        
        let formattedPrice = "Rp \(price)"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "d MMM, yyyy"
        let currentDate = dateFormatter.string(from: Date())
        
        let newProject = ProjectModel(
            title: title,
            description: description,
            client: client,
            clientEmail: email,
            date: currentDate,
            amount: formattedPrice,
            status: true, // Unpaid
            isCompleted: false, // Ongoing
            proofOfWork: "",
            platformIcon: "manual_icon"
        )
        
        let projectRef = dbRef.child("users").child(uid).child("projects").childByAutoId()
        projectRef.setValue(newProject.toDictionary())
    }
    
    // MARK: - 3. PAYMENT LOGIC
    func markAsPaid(project: ProjectModel) {
        guard let uid = userId else { return }
        dbRef.child("users").child(uid).child("projects").child(project.id).updateChildValues(["status": false])
        
        let newTransaction = Transaction(
            projectId: project.id,
            title: project.title,
            date: Date().formatted(date: .abbreviated, time: .omitted),
            status: "Completed",
            invoiceNumber: "INV-\(Int.random(in: 10000...99999))",
            platformIcon: project.platformIcon
        )
        dbRef.child("users").child(uid).child("transactions").childByAutoId().setValue(newTransaction.toDictionary())
    }
    
    func markAsUnpaid(projectID: String) {
        guard let uid = userId else { return }
        dbRef.child("users").child(uid).child("projects").child(projectID).updateChildValues(["status": true])
        
        let transRef = dbRef.child("users").child(uid).child("transactions")
        transRef.queryOrdered(byChild: "projectId").queryEqual(toValue: projectID)
            .observeSingleEvent(of: .value) { snapshot in
                for child in snapshot.children {
                    if let childSnap = child as? DataSnapshot {
                        childSnap.ref.removeValue()
                    }
                }
            }
    }
    
    // MARK: - 4. COMPLETION LOGIC
    
    // Fungsi A: Toggle biasa (Tombol Mark as Done)
    func toggleProjectCompletion(project: ProjectModel) {
        guard let uid = userId else { return }
        let newStatus = !project.isCompleted
        dbRef.child("users").child(uid).child("projects").child(project.id).updateChildValues(["isCompleted": newStatus])
    }
    
    // Fungsi B: Complete dengan Upload File (INI YANG HILANG SEBELUMNYA)
    func completeProject(projectID: String, fileName: String) {
        guard let uid = userId else { return }
        let updates: [String: Any] = [
            "isCompleted": true,
            "proofOfWork": fileName
        ]
        dbRef.child("users").child(uid).child("projects").child(projectID).updateChildValues(updates) { error, _ in
            if let error = error {
                print("Error completing project: \(error.localizedDescription)")
            } else {
                print("Project completed with file: \(fileName)")
            }
        }
    }
    
    // MARK: - 5. DELETE
    func deleteProject(projectID: String) {
        guard let uid = userId else { return }
        dbRef.child("users").child(uid).child("projects").child(projectID).removeValue()
    }
}
