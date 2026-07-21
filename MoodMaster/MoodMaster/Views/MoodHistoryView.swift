//
//  MoodHistoryView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 09.07.26.
//

import SwiftUI
import CoreData

struct MoodHistoryView: View {
    //  Zugriff auf den aktuell angemeldeten User
    @EnvironmentObject private var authManager: AuthManager
    
    var body: some View {
        if let currentUser = authManager.currentUser {
            // Übergibt den User an die Liste, damit nur SEINE Einträge geladen werden
            MoodHistoryList(user: currentUser)
        } else {
            ContentUnavailableView(
                "Nicht angemeldet",
                systemImage: "person.crop.circle.badge.exclamationmark",
                description: Text("Bitte melde dich an, um deine Historie zu sehen.")
            )
        }
    }
}


struct MoodHistoryList: View {
    @Environment(\.managedObjectContext) private var viewContext
    
   
    @FetchRequest private var entries: FetchedResults<MoodEntry>
    
    init(user: User) {
        
        _entries = FetchRequest(
            sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
            predicate: NSPredicate(format: "user == %@", user),
            animation: .default
        )
    }
    
    var body: some View {
        Group {
            if entries.isEmpty {
                ContentUnavailableView(
                    "Keine Einträge",
                    systemImage: "clock.badge.exclamationmark",
                    description: Text("Du hast noch keine Stimmungen geloggt.")
                )
            } else {
                List {
                    ForEach(entries) { entry in
                        NavigationLink(destination: MoodResultView(entry: entry, onReset: nil)) {
                            HStack(spacing: 15) {
                                Text(entry.moodscore.moodText)
                                    .font(.title3)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(formatDate(entry.date))
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    
                                    if let note = entry.note {
                                        Text(note)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                            .lineLimit(1)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .onDelete(perform: deleteEntries)
                }
            }
        }
        .navigationTitle("Deine Historie")
    }
    
    
    private func deleteEntries(at offsets: IndexSet) {
        withAnimation {
            offsets.map { entries[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Fehler beim Löschen des Eintrags: \(error.localizedDescription)")
            }
        }
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "Unbekanntes Datum" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "de_DE")
        return formatter.string(from: date)
    }
}
