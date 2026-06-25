//
//  MoodMasterApp.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 11.06.26.
//

import SwiftUI
import CoreData

@main
struct MoodMasterApp: App { // Dein originaler Name bleibt hier stehen!
    
    // 1. DIESE ZEILE NEU HINZUFÜGEN: Lädt deinen Core Data Verwalter
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                // 2. DIESE ZEILE NEU HINZUFÜGEN: Übergibt die Datenbank an die Oberfläche
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
