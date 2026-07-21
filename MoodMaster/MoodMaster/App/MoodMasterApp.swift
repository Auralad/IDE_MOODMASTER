//
//  MoodMasterApp.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 11.06.26.
//

import SwiftUI
import CoreData

@main
struct MoodMasterApp: App {
    let persistenceController = PersistenceController.shared
    
    @StateObject private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.currentUser != nil {
                    
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .environment(\.managedObjectContext, persistenceController.container.viewContext)
            .environmentObject(authManager)
            .onAppear {
                authManager.loadSession(context: persistenceController.container.viewContext)
            }
        }
    }
}
