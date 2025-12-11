//
//  EditProfileView.swift
//  ALP_MobComp
//
//  Created by student on 28/11/25.
//

import SwiftUI
import FirebaseAuth
import FirebaseDatabase

struct EditProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    // State Form
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var bank: String = ""
    @State private var accountNumber: String = ""
    @State private var connectTo: String = "Fiverr"
    
    // State UI
    @State private var isLoading = false
    @State private var showSuccessAlert = false // 🔥 State untuk memunculkan Alert
    
    var body: some View {
        VStack {
            // MARK: - Header
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                }
                Spacer()
            }
            .overlay(
                Text("Edit Profile")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
            )
            .padding()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    // MARK: - Profile Picture
                    ZStack(alignment: .bottomTrailing) {
                        Image(systemName: "pawprint.circle.fill")
                            .resizable()
                            .frame(width: 100, height: 100)
                            .foregroundColor(.brown)
                        
                        Button(action: {}) {
                            Circle()
                                .fill(Color(red: 0.15, green: 0.45, blue: 0.25))
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "pencil")
                                        .foregroundColor(.white)
                                        .font(.caption)
                                )
                        }
                    }
                    .padding(.top)
                    
                    // MARK: - Personal Info Card
                    settingsCard {
                        VStack(alignment: .leading, spacing: 12) {
                            customField(label: "Name", text: $name)
                            
                            customField(label: "E-Mail", text: $email)
                                .disabled(true)
                                .opacity(0.6)
                            
                            customField(label: "Mobile Number", text: $phone)
                                .keyboardType(.phonePad)
                            
                            saveButton()
                        }
                    }
                    
                    // MARK: - Bank Info Card
                    settingsCard {
                        VStack(alignment: .leading, spacing: 12) {
                            customField(label: "Bank", text: $bank)
                            customField(label: "Bank Account Number", text: $accountNumber)
                                .keyboardType(.numberPad)
                            
                            HStack {
                                Text("Connect to")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                Spacer()
                                
                                HStack {
                                    Text(connectTo)
                                    Button(action: {}) {
                                        Image(systemName: "plus")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(.gray.opacity(0.4), lineWidth: 1)
                                )
                            }
                            
                            saveButton()
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
        // 🔥 ALERT SUKSES
        .alert("Profile Updated", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your changes have been saved successfully.")
        }
        .onAppear {
            if let user = authVM.currentUser {
                self.name = user.fullName
                self.email = user.email
                self.phone = user.phoneNumber
                self.bank = user.bankName
                self.accountNumber = user.bankNumber
            }
        }
    }
    
    // MARK: - LOGIC SAVE TO FIREBASE
    func saveChanges() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        
        // Update Local Object
        var updatedUser = authVM.currentUser
        updatedUser?.fullName = name
        updatedUser?.phoneNumber = phone
        updatedUser?.bankName = bank
        updatedUser?.bankNumber = accountNumber
        
        // Simpan ke Realtime Database
        let dbRef = Database.database().reference()
        let updates: [String: Any] = [
            "fullName": name,
            "phoneNumber": phone,
            "bankName": bank,
            "bankNumber": accountNumber
        ]
        
        dbRef.child("users").child(uid).updateChildValues(updates) { error, _ in
            isLoading = false
            if error == nil {
                // Sukses
                authVM.currentUser = updatedUser
                
                // 🔥 UPDATE DISINI: Tampilkan Alert, JANGAN dismiss
                showSuccessAlert = true
                
            } else {
                print("Error updating profile: \(error!.localizedDescription)")
            }
        }
    }
    
    //MARK: - Components
    @ViewBuilder
    func customField(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            TextField("", text: text)
                .padding(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.gray.opacity(0.4), lineWidth: 1)
                )
        }
    }
    
    @ViewBuilder
    func saveButton() -> some View {
        Button(action: {
            saveChanges()
        }) {
            if isLoading {
                ProgressView().tint(.white)
            } else {
                Text("Save Changes")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.15, green: 0.45, blue: 0.25))
                    .cornerRadius(10)
                    .foregroundColor(.white)
            }
        }
        .padding(.top, 6)
        .disabled(isLoading)
    }
    
    @ViewBuilder
    func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading) {
            content()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.5), radius: 3, x: 0, y: 3)
        .padding(.horizontal)
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AuthViewModel())
}
