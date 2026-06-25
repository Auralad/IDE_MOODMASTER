//
//  ContentView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 11.06.26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    
    // 1. FEHLER BEHOBEN: Schließende Klammer bei ) ergänzt
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
        animation: .default)
    private var entries: FetchedResults<MoodEntry>
    
    var body: some View {
        // WICHTIG: NavigationView hinzugefügt, damit Title und Toolbar sichtbar sind
        NavigationView {
            VStack {
                if entries.isEmpty {
                    Text("Es sind noch keine Einträge vorhanden.\nBitte betätige das Plus-Icon, um einen Test-Eintrag zu erstellen.")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    List {
                        ForEach(entries) { entry in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    
                                    Text("Stimmung: \(entry.moodscore)/5")
                                        .font(.headline)
                                    Spacer()
                                    Text(entry.date ?? Date(), style: .date)
                                }
                                
                                if let note = entry.note, !note.isEmpty {
                                    Text(note)
                                        .font(.body)
                                        .italic()
                                }
                                
                                if let imageString = entry.imageURL, let url = URL(string: imageString){
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .scaledToFill()
                                                .frame(height: 180)
                                                .cornerRadius(10)
                                                .clipped()
                                            
                                        case .failure(_):
                                            Image(systemName: "photo")
                                                .foregroundColor(.gray)
                                            
                                        case .empty:
                                            ProgressView()
                                                .frame(maxWidth: .infinity)
                                                .padding()
                                            
                                        @unknown default:
                                            EmptyView()
                                        }
                                    }
                                    .padding(.top, 5)
                                }
                            }
                        }
                        .onDelete(perform: deleteEntries)
                    }
                }
            }
            .navigationTitle("Mood Master")
            .toolbar {
                Button(action: addTestEntry) { // Schreibweise angepasst (großes E)
                        Label("Eintrag hinzufügen", systemImage: "plus")
                        }
                    }
                }
            }
    
    
    
    
    private func addTestEntry() {
        
        Task {
            
            let apiData = await NetworkManager.shared.fetchAllData()
            
            await MainActor.run {
                let newEntry = MoodEntry(context: viewContext)
                newEntry.id = UUID()
                newEntry.date = Date()
                newEntry.moodscore = Int16.random(in: 1...5) // moodScore mit großem S und Int16 (da Core Data Integer 16 nutzt)
                
                newEntry.note = """
                                    🌍 Wetter in Berlin: \(apiData.cond) bei \(String(format: "%.1f", apiData.temp))°C
                                    ✍️ Zitat des Tages: "\(apiData.quote)" — \(apiData.author)
                                """
                newEntry.imageURL = apiData.image
                
                saveContext()
            }
        }
    }
    
    
    private func deleteEntries(offsets: IndexSet) {
        withAnimation {
            // 5. FEHLER BEHOBEN: Die Syntax für das Löschen in Core Data korrigiert
            offsets.map { entries[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }
    
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Fehler beim Speichern: \(nsError), \(nsError.userInfo)")
        }
    }
}
