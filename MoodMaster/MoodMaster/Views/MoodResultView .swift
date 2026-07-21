//
//  MoodResultView.swift
//  MoodMaster
//

import SwiftUI
import CoreData

struct MoodResultView: View {
    @EnvironmentObject private var authManager: AuthManager
    
    let entry: MoodEntry?
    var onReset: (() -> Void)?
    
    var body: some View {
        if let currentUser = authManager.currentUser {
            MoodResultContentView(currentUser: currentUser, entry: entry, onReset: onReset)
        } else {
            ContentUnavailableView(
                "Nicht angemeldet",
                systemImage: "person.crop.circle.badge.exclamationmark",
                description: Text("Bitte melde dich an, um dein Dashboard zu sehen.")
            )
        }
    }
}

// 📦 Unter-View: Kümmert sich um das gefilterte Laden aus Core Data
private struct MoodResultContentView: View {
    let currentUser: User
    let entry: MoodEntry?
    var onReset: (() -> Void)?
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest private var allEntries: FetchedResults<MoodEntry>
    
    init(currentUser: User, entry: MoodEntry?, onReset: (() -> Void)?) {
        self.currentUser = currentUser
        self.entry = entry
        self.onReset = onReset
        
        _allEntries = FetchRequest(
            sortDescriptors: [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)],
            predicate: NSPredicate(format: "user == %@", currentUser),
            animation: .default
        )
    }
    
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
                        VStack(spacing: 20) {
                            
                            
                            moodHeaderImage(for: currentEntry)
                            
                            
                            moodDetailCard(for: currentEntry)
                            
                            
                            ActivitySuggestionCard(moodScore: currentEntry.moodscore, date: currentEntry.date)
                            
                            
                            MoodChartView(entries: Array(allEntries))
                        }
                        .padding(.bottom, 20)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    
    @ViewBuilder
    private func moodHeaderImage(for currentEntry: MoodEntry) -> some View {
        if let imageString = currentEntry.imageURL, let url = URL(string: imageString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure(_):
                    Image(systemName: "photo.on.rectangle")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                case .empty:
                    ProgressView()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 240)
            .frame(maxWidth: .infinity)
            .clipped()
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            .padding(.horizontal, 20)
            .padding(.top, 10)
        }
    }
    
   
    private func moodDetailCard(for currentEntry: MoodEntry) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Gefühl: \(currentEntry.moodscore.moodText)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            Divider()
            
            if let note = currentEntry.note {
                Text(note)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .lineSpacing(4)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 3)
        .padding(.horizontal, 20)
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
                Text("Schnell Testdaten generieren")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.top, 10)
        }
        .padding()
    }
    
    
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
                        newEntry.user = currentUser
                    }
                }
            }
        }
        try? viewContext.save()
    }
}
