//
//  Persistence.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 11.06.26.
//

import CoreData

struct PersistenceController {
    // Eine gemeinsame Instanz für die gesamte App (Singleton Pattern)
    static let shared = PersistenceController()

    // Der Container, der die Core Data Datei lädt
    let container: NSPersistentContainer

    init() {
        // ⚠️ WICHTIG: Ersetze "Model" hier mit dem exakten Namen deiner .xcdatamodeld-Datei!
        container = NSPersistentContainer(name: "Model")
        
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                // Wenn hier ein Fehler auftritt, stimmt meistens der Name oben nicht
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
    }
}
