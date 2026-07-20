//
//  ActivitySuggestionCard.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 20.07.26.
//

import SwiftUI

struct ActivitySuggestionCard: View {
    let moodScore: Int16
    let date: Date?
    
    
    private var suggestion: String? {
        guard moodScore <= 2 else { return nil }
        
        let pool = [
            "Nimm dir 5 Minuten Zeit für tiefes Ein- und Ausatmen. 🧘‍♂️",
            "Trink ein großes Glas Wasser und strecke dich einmal ausgiebig. 💧",
            "Mach einen kurzen 10-Minuten-Spaziergang an der frischen Luft. 🚶‍♂️",
            "Schreibe drei Kleinigkeiten auf, die heute trotz allem okay waren. 📝",
            "Höre einen Song, der dir unwillkürlich ein Lächeln ins Gesicht zaubert. 🎵",
            "Gönn dir eine kurze Pause vom Bildschirm und mach dir einen warmen Tee. 🫖",
            "Sende einer Person, die du magst, eine kurze, nette Nachricht. 💬"
        ]
        
        let targetDate = date ?? Date()
        let day = Calendar.current.component(.day, from: targetDate)
        let index = day % pool.count
        
        return pool[index]
    }
    
    var body: some View {
        if let suggestion = suggestion {
            HStack(spacing: 15) {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundColor(.orange)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Zeit für dich selbst")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(suggestion)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.orange.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.orange.opacity(0.2), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }
}
