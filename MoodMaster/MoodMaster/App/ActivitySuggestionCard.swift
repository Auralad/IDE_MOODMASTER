//
//  ActivitySuggestionCard.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 20.07.26


import SwiftUI

struct ActivitySuggestionCard: View {
    let moodScore: Int16
    let date: Date?
    
   
    private var cardConfig: (title: String, icon: String, color: Color, pool: [String])? {
        switch moodScore {
        case 1...2:
            // Low Energy / Self-Care
            return (
                title: "Zeit für dich selbst",
                icon: "sparkles",
                color: .orange,
                pool: [
                    "Nimm dir 5 Minuten Zeit für tiefes Ein- und Ausatmen. 🧘‍♂️",
                    "Trink ein großes Glas Wasser und strecke dich einmal ausgiebig. 💧",
                    "Mach einen kurzen 10-Minuten-Spaziergang an der frischen Luft. 🚶‍♂️",
                    "Schreibe drei Kleinigkeiten auf, die heute trotz allem okay waren. 📝",
                    "Höre einen Song, der dir unwillkürlich ein Lächeln ins Gesicht zaubert. 🎵",
                    "Gönn dir eine kurze Pause vom Bildschirm und mach dir einen warmen Tee. 🫖",
                    "Sende einer Person, die du magst, eine kurze, nette Nachricht. 💬"
                ]
            )
            
        case 4...5:
            // High Energy / Positive Impulse
            return (
                title: "Positive Energie nutzen",
                icon: "sun.max.fill",
                color: .green,
                pool: [
                    "Teile deine gute Laune: Ruf jemanden an, den du lange nicht gehört hast! 📞",
                    "Nutze deine Energie für ein kreatives Projekt oder dein Lieblingshobby. 🎨",
                    "Planst du schon dein Wochenende? Setze eine schöne Aktivität auf die Liste! 📅",
                    "Schreibe auf, was genau deinen Tag heute so gut gemacht hat. 🌟",
                    "Mach einem Mitmenschen oder Kollegen heute eine unerwartete Freude. 🎁",
                    "Nutze den Schwung, um eine Aufgabe anzupacken, die du vor dir hergeschoben hast. 🚀",
                    "Gönne dir etwas Besonderes, um deinen Tag zu feiern! 🎉"
                ]
            )
            
        default:
            // Bei Score 3 (Neutral) oder undefinierten Werten zeigen wir optional nichts oder neutrale Impulse
            return (
                title: "Tages-Impuls",
                icon: "leaf.fill",
                color: .blue,
                pool: [
                    "Ein kurzer Moment des Innehaltens: Wie fühlt sich dein Körper gerade an? 🌿",
                    "Mach einen kurzen Dehn-Check für Nacken und Schultern. 🧘",
                    "Trink einen Schluck frisches Wasser für neue Energie. 💧"
                ]
            )
        }
    }
    
    // Ermittelt die konkrete Aktivität für den Tag
    private var currentSuggestion: (title: String, icon: String, color: Color, text: String)? {
        guard let config = cardConfig else { return nil }
        
        let targetDate = date ?? Date()
        let day = Calendar.current.component(.day, from: targetDate)
        let index = day % config.pool.count
        
        return (config.title, config.icon, config.color, config.pool[index])
    }
    
    var body: some View {
        if let suggestion = currentSuggestion {
            HStack(spacing: 15) {
                Image(systemName: suggestion.icon)
                    .font(.title2)
                    .foregroundColor(suggestion.color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.title)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(suggestion.text)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(suggestion.color.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(suggestion.color.opacity(0.2), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }
}
