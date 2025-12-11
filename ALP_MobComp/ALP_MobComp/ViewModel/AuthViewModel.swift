import Foundation
import FirebaseAuth
import FirebaseDatabase
import SwiftUI
import GoogleSignIn
import FirebaseCore
import AuthenticationServices // Import untuk Apple
import CryptoKit // Import untuk Nonce

// Tambahkan NSObject agar bisa jadi Delegate Apple
class AuthViewModel: NSObject, ObservableObject {
    @Published var currentUser: UserModel?
    @Published var isLoggedIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    // Variabel untuk menyimpan kode keamanan Apple sementara
    fileprivate var currentNonce: String?
    
    private let dbRef = Database.database().reference()
    
    override init() {
        super.init()
        checkLoginStatus()
    }
    
    // Cek status login saat aplikasi dibuka
    func checkLoginStatus() {
        if let user = Auth.auth().currentUser {
            self.fetchUserData(uid: user.uid)
        } else {
            self.isLoggedIn = false
        }
    }
    
    // MARK: - SIGN IN WITH APPLE (Start)
    func startAppleSignIn() {
        isLoading = true
        errorMessage = nil
        
        // 1. Buat Nonce
        let nonce = AppleSignInUtils.randomNonceString()
        currentNonce = nonce
        
        // 2. Siapkan Request
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = AppleSignInUtils.sha256(nonce)
        
        // 3. Tampilkan Sheet Login
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    // MARK: - SIGN IN WITH GOOGLE
    func signInWithGoogle() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else { return }
        
        isLoading = true
        errorMessage = nil
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = "Google Sign In Gagal: \(error.localizedDescription)"
                self.isLoading = false
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else { return }
            
            let accessToken = user.accessToken.tokenString
            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
            
            self.firebaseSignIn(credential: credential, email: user.profile?.email, fullName: user.profile?.name ?? "Google User")
        }
    }
    
    // MARK: - SIGN UP EMAIL
    func signUp(email: String, pass: String, fullName: String) {
        guard !email.isEmpty, !pass.isEmpty, !fullName.isEmpty else {
            self.errorMessage = "Mohon lengkapi semua data."
            return
        }
        isLoading = true
        Auth.auth().createUser(withEmail: email, password: pass) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                self.errorMessage = self.handleAuthError(error)
                self.isLoading = false
                return
            }
            guard let uid = result?.user.uid else { return }
            self.saveUserToDatabase(uid: uid, email: email, fullName: fullName)
        }
    }
    
    // MARK: - SIGN IN EMAIL
    func signIn(email: String, pass: String) {
        guard !email.isEmpty, !pass.isEmpty else {
            self.errorMessage = "Email dan Password kosong."
            return
        }
        isLoading = true
        Auth.auth().signIn(withEmail: email, password: pass) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                self.errorMessage = self.handleAuthError(error)
                self.isLoading = false
                return
            }
            if let uid = result?.user.uid { self.fetchUserData(uid: uid) }
        }
    }
    
    // MARK: - SIGN OUT
    func signOut() {
        do {
            try Auth.auth().signOut()
            self.currentUser = nil
            self.isLoggedIn = false
        } catch {
            self.errorMessage = "Gagal logout"
        }
    }
    
    // MARK: - CENTRALIZED FIREBASE SIGN IN
    private func firebaseSignIn(credential: AuthCredential, email: String?, fullName: String) {
        Auth.auth().signIn(with: credential) { [weak self] authResult, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                return
            }
            
            guard let uid = authResult?.user.uid else { return }
            self.checkAndCreateUser(uid: uid, email: email ?? "", fullName: fullName)
        }
    }
    
    // MARK: - DATABASE HELPERS
    private func checkAndCreateUser(uid: String, email: String, fullName: String) {
        dbRef.child("users").child(uid).observeSingleEvent(of: .value) { [weak self] snapshot in
            guard let self = self else { return }
            if snapshot.exists() {
                self.fetchUserData(uid: uid)
            } else {
                self.saveUserToDatabase(uid: uid, email: email, fullName: fullName)
            }
        }
    }
    
    private func saveUserToDatabase(uid: String, email: String, fullName: String) {
        let newUser = UserModel(
            id: uid, fullName: fullName, email: email,
            joinedDate: Date().formatted(date: .abbreviated, time: .omitted)
        )
        self.dbRef.child("users").child(uid).setValue(newUser.toDictionary()) { error, _ in
            self.fetchUserData(uid: uid)
        }
    }
    
    private func fetchUserData(uid: String) {
        dbRef.child("users").child(uid).observeSingleEvent(of: .value) { snapshot in
            if let user = UserModel(snapshot: snapshot) {
                DispatchQueue.main.async { self.currentUser = user; self.isLoggedIn = true; self.isLoading = false }
            } else {
                DispatchQueue.main.async { self.currentUser = UserModel(id: uid, fullName: "User", email: ""); self.isLoggedIn = true; self.isLoading = false }
            }
        }
    }
    
    private func handleAuthError(_ error: Error) -> String {
        return error.localizedDescription
    }
}

// MARK: - EXTENSION: APPLE SIGN IN DELEGATE
extension AuthViewModel: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    
    // 1. Mengatur Window untuk Popup
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return UIWindow() }
        return window
    }
    
    // 2. Saat Login Apple Berhasil
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else { return }
        
        guard let nonce = currentNonce,
              let appleIDToken = appleIDCredential.identityToken,
              let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            print("Error fetching token/nonce")
            return
        }
        
//        let credential = FirebaseAuth.OAuthProvider.credential(
//            withProviderID: "apple.com",
//            idToken: idTokenString,
//            rawNonce: nonce
//        )
//        
        // Ambil nama (Hanya tersedia saat login PERTAMA kali)
        var fullName = "Apple User"
        if let nameComp = appleIDCredential.fullName {
            let formatter = PersonNameComponentsFormatter()
            fullName = formatter.string(from: nameComp)
        }
        
        let email = appleIDCredential.email
        
        // Login ke Firebase
//        self.firebaseSignIn(credential: credential, email: email, fullName: fullName)
    }
    
    // 3. Saat Login Apple Gagal / Dibatalkan
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Apple Sign In Failed: \(error.localizedDescription)")
        self.isLoading = false
        self.errorMessage = "Login Apple dibatalkan."
    }
}
