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
    //  Zugriff auf den AuthManager für Logout und User-Zuweisung
    @EnvironmentObject private var authManager: AuthManager
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
        animation: .default)
    private var entries: FetchedResults<MoodEntry>
    
    @State private var selectedTab: Int = 1
    @State private var isLoading: Bool = false
    
    //  Steuerung des Bestätigungs-Dialogs beim Abmelden
    @State private var showLogoutConfirmation = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            // --- TAB 1 ---
            NavigationStack {
                VStack {
                    if isLoading {
                        VStack(spacing: 20) {
                            ProgressView().scaleEffect(1.5)
                            Text("Hole dein Zitat und Wetter des Tages...")
                                .foregroundColor(.gray)
                        }
                    } else {
                      
                        MoodInputView { chosenScore, noteText in
                            saveCurrentMood(score: chosenScore, noteText: noteText)
                        }
                    }
                }
                .navigationTitle("Stimmung loggen")
            }
            .tabItem {
                Label("Eintragen", systemImage: "plus.circle.fill")
            }
            .tag(0)
            
            // --- TAB 2 ---
            NavigationStack {
                MoodResultView(entry: nil) {
                    withAnimation {
                        selectedTab = 0
                    }
                }
                .navigationTitle("Mood Master")
                
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(role: .destructive) {
                            showLogoutConfirmation = true
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.red)
                        }
                    }
                }
                // Bestätigung vor dem Ausloggen
                .confirmationDialog("Möchtest du dich wirklich abmelden?", isPresented: $showLogoutConfirmation, titleVisibility: .visible) {
                    Button("Abmelden", role: .destructive) {
                        authManager.logout()
                    }
                    Button("Abbrechen", role: .cancel) { }
                }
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
    
    // Speichert Stimmung, Tagebucheintrag, API-Daten und User-Verknüpfung
    private func saveCurrentMood(score: Int, noteText: String) {
        isLoading = true
        Task {
            let apiData = await NetworkManager.shared.fetchAllData()
            await MainActor.run {
                let newEntry = MoodEntry(context: viewContext)
                newEntry.id = UUID()
                newEntry.date = Date()
                newEntry.moodscore = Int16(score)
                
                // Fügt Tagebuchnotiz (falls vorhanden) mit Wetter & Zitat zusammen
                
                var combinedNote = ""
                let cleanNote = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
                
                if !cleanNote.isEmpty {
                    combinedNote += "📓 Gedanken:\n\(cleanNote)\n\n"
                }
                
                combinedNote += """
                🌍 Wetter in Berlin: \(apiData.cond) bei \(String(format: "%.1f", apiData.temp))°C
                
                ✍️ Zitat des Tages: 
                "\(apiData.quote)" — \(apiData.author)
                """
                
                newEntry.note = combinedNote
                newEntry.imageURL = apiData.image
                
              
                newEntry.user = authManager.currentUser
                
                try? viewContext.save()
                isLoading = false
                
               
                withAnimation {
                    selectedTab = 1
                }
            }
        }
    }
}
