//
//  MoodInputView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 25.06.26.
//

import SwiftUI

struct MoodInputView: View {
    @State private var selectedMood: Double = 3.0
    
    var onSave: (Int) -> Void
    
    // HIER PASSIERT DIE MAGIE: Der Übersetzer von Zahl zu Text

    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            // Begrüßung
            Text("Hallo Marius! ✨\nWie fühlst du dich heute?")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Hier nutzen wir jetzt die neue Text-Beschreibung statt der Zahlen
            Text(Int(selectedMood).moodText)
                .font(.title) // Etwas größer für bessere Wirkung
                .fontWeight(.bold)
                .foregroundColor(.blue)
                .padding(.top, 10)
                .frame(height: 40) // Reserviert Platz, damit das Layout beim Schieben nicht springt
            
            // Der Slider
            Slider(value: $selectedMood, in: 1...5, step: 1) {
                Text("Stimmungsregler")
            } minimumValueLabel: {
                Text("1").font(.subheadline).foregroundColor(.gray)
            } maximumValueLabel: {
                Text("5").font(.subheadline).foregroundColor(.gray)
            }
            .accentColor(.blue)
            .padding(.horizontal, 10)
            
            Spacer()
            
            // Speicher-Button
            Button(action: {
                onSave(Int(selectedMood))
            }) {
                Text("Stimmung speichern")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 30)
        }
    }
}
