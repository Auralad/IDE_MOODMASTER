//
//  MoodResultView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 09.07.26.
//

import SwiftUI
import CoreData

struct MoodHistoryView: View {
    // 1. Zugriff auf Core Data, um Einträge löschen zu können
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
        animation: .default)
    private var entries: FetchedResults<MoodEntry>
    
    var body: some View {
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
            // 2. HIER WIRD DAS WISCHEN ELEKTRONISCH AKTIVIERT
            .onDelete(perform: deleteEntries)
        }
        .navigationTitle("Deine Historie")
        // 3. BONUS: Ein "Bearbeiten"-Knopf oben rechts für komfortables Löschen mehrerer Einträge
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                EditButton()
            }
        }
    }
    
    // 4. DIE LÖSCH-LOGIK: Entfernt den Eintrag aus Core Data und speichert das Ergebnis
    private func deleteEntries(at offsets: IndexSet) {
        withAnimation {
            // Geht alle ausgewählten Zeilen durch und löscht sie aus dem Speicher
            offsets.map { entries[$0] }.forEach(viewContext.delete)
            
            // Speichert die Änderung dauerhaft ab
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
