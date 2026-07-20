//
//  MoodResultView.swift
//  MoodMaster
//

import SwiftUI
import CoreData

struct MoodResultView: View {
    
    let entry: MoodEntry?
    var onReset: (() -> Void)?
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
        animation: .default)
    private var allEntries: FetchedResults<MoodEntry>
    
    private var activeEntry: MoodEntry? {
        entry ?? allEntries.first
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemBackground), Color(.systemGroupedBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if allEntries.isEmpty || activeEntry == nil || activeEntry?.isDeleted == true {
                emptyStateView
            } else {
                if let currentEntry = activeEntry {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 25) {
                            
                            // 1. Großes Bild mit Text-Overlay
                            moodHeaderImage(for: currentEntry)
                            
                            // ✨ NEU & AUSGELAGERT: Aktivitäts-Vorschlag
                            ActivitySuggestionCard(moodScore: currentEntry.moodscore, date: currentEntry.date)
                            
                            // 📊 NEU & AUSGELAGERT: Das Diagramm (wir konvertieren FetchedResults in ein Array)
                            MoodChartView(entries: Array(allEntries))
                        }
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // --- Subview: Header-Bild (Bleibt hier, da es kompakt ist) ---
    @ViewBuilder
    private func moodHeaderImage(for currentEntry: MoodEntry) -> some View {
        if let imageString = currentEntry.imageURL, let url = URL(string: imageString) {
            Color.clear
                .frame(height: 460)
                .frame(maxWidth: .infinity)
                .overlay(
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image): image.resizable().scaledToFill()
                        case .failure(_): Image(systemName: "photo.on.rectangle").font(.largeTitle).foregroundColor(.gray)
                        case .empty: ProgressView()
                        @unknown default: EmptyView()
                        }
                    }
                )
                .clipped()
                .cornerRadius(24)
                .shadow(color: Color.black.opacity(0.12), radius: 20, x: 0, y: 10)
                .overlay(
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Gefühl: \(currentEntry.moodscore.moodText)")
                            .font(.headline)
                            .foregroundColor(.white)
                        Divider().background(Color.white.opacity(0.3))
                        if let note = currentEntry.note {
                            Text(note)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                                .multilineTextAlignment(.leading)
                                .lineSpacing(3)
                                .minimumScaleFactor(0.8)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .cornerRadius(20)
                    .padding(12)
                    , alignment: .bottom
                )
                .padding(.horizontal, 20)
                .padding(.top, 10)
        }
    }
    
    // --- Subview: Leeres Dashboard ---
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.text.square")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("Noch kein Dashboard verfügbar")
                .font(.title3)
                .fontWeight(.bold)
            Text("Wechsle unten auf 'Eintragen', um dein Gefühlsbarometer zu starten.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Button(action: generateTestData) {
                Text("🛠️ Schnell Testdaten generieren")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.top, 10)
        }
        .padding()
    }
    
    // Testdaten-Generator
    private func generateTestData() {
        let calendar = Calendar.current
        let now = Date()
        for monthOffset in -5...(-1) {
            if let monthDate = calendar.date(byAdding: .month, value: monthOffset, to: now) {
                for dayOffset in [4, 18] {
                    if let finalDate = calendar.date(byAdding: .day, value: dayOffset, to: monthDate) {
                        let newEntry = MoodEntry(context: viewContext)
                        newEntry.id = UUID()
                        newEntry.date = finalDate
                        newEntry.moodscore = Int16(Int.random(in: 1...5))
                        newEntry.note = "Test vom \(finalDate.formatted(date: .abbreviated, time: .omitted))"
                        newEntry.imageURL = "https://images.dog.ceo/breeds/corgi-cardigan/n02113158_1876.jpg"
                    }
                }
            }
        }
        try? viewContext.save()
    }
}
