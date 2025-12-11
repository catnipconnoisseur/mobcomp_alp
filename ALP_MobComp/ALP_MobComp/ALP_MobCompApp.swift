//
//  ALP_MobCompApp.swift
//  ALP_MobComp
//
//  Created by Bernardo Frederick Kowe on 25/11/25.
//

import SwiftUI
import FirebaseCore // 1. Import Firebase Core

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    
    // Inisialisasi Firebase
    FirebaseApp.configure()
    print("Firebase Configured!")
    
    return true
  }
}

@main
struct ALP_MobCompApp: App {
    // 3. Hubungkan AppDelegate ke SwiftUI App
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    // Create AuthViewModel once and keep it for the app lifecycle
    @StateObject private var authVM = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            // Inject authVM globally so every child view can use @EnvironmentObject
            ContentView()
                .environmentObject(authVM)
        }
    }
}
