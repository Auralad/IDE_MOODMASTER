//
//  ContentView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 11.06.26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
        animation: .default)
    private var entries: FetchedResults<MoodEntry>
    
    // 🎛️ Steuert, welcher Tab aktiv ist (0 = Eintragen, 1 = Dashboard, 2 = Historie)
    // Wir starten direkt auf dem Dashboard!
    @State private var selectedTab: Int = 1
    @State private var isLoading: Bool = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            // --- TAB 1: STIMMUNG EINTRAGEN ---
            NavigationStack {
                VStack {
                    if isLoading {
                        VStack(spacing: 20) {
                            ProgressView().scaleEffect(1.5)
                            Text("Hole dein Zitat und Wetter des Tages...")
                                .foregroundColor(.gray)
                        }
                    } else {
                        MoodInputView { chosenScore in
                            saveCurrentMood(score: chosenScore)
                        }
                    }
                }
                .navigationTitle("Stimmung loggen")
            }
            .tabItem {
                Label("Eintragen", systemImage: "plus.circle.fill")
            }
            .tag(0)
            
            // --- TAB 2: DASHBOARD (Bild & Liniendiagramm) ---
            NavigationStack {
                // Wir übergeben 'nil', damit die View automatisch immer das aktuellste lädt
                MoodResultView(entry: nil) {
                    // Falls im Dashboard das Reset ausgelöst wird, springen wir zum Eintragen-Tab
                    withAnimation {
                        selectedTab = 0
                    }
                }
                .navigationTitle("Mood Master")
            }
            .tabItem {
                Label("Dashboard", systemImage: "heart.text.square.fill")
            }
            .tag(1)
            
            // --- TAB 3: HISTORIE ---
            NavigationStack {
                MoodHistoryView()
            }
            .tabItem {
                Label("Historie", systemImage: "clock.fill")
            }
            .tag(2)
        }
    }
    
    // Die Netzwerk- und Speicherlogik, jetzt mit automatischer Tab-Steuerung
    private func saveCurrentMood(score: Int) {
        isLoading = true
        Task {
            let apiData = await NetworkManager.shared.fetchAllData()
            await MainActor.run {
                let newEntry = MoodEntry(context: viewContext)
                newEntry.id = UUID()
                newEntry.date = Date()
                newEntry.moodscore = Int16(score)
                
                newEntry.note = """
                🌍 Wetter in Berlin: \(apiData.cond) bei \(String(format: "%.1f", apiData.temp))°C
                
                ✍️ Zitat des Tages: 
                "\(apiData.quote)" — \(apiData.author)
                """
                newEntry.imageURL = apiData.image
                
                try? viewContext.save()
                isLoading = false
                
                // 🪄 DIE MAGIE: Nach dem Speichern wechseln wir geschmeidig zum Dashboard rüber!
                withAnimation {
                    selectedTab = 1
                }
            }
        }
    }
}
