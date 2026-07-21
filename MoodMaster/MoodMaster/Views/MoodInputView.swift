//
//  MoodInputView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 25.06.26.
//

import SwiftUI

struct MoodInputView: View {
    @EnvironmentObject private var authManager: AuthManager
    
    @State private var selectedMood: Double = 3.0
    
    @State private var journalNote: String = ""
    
    
    var onSave: (Int, String) -> Void
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 25) {
                
                // Begrüßung
                Text("Hallo \(authManager.currentUser?.name ?? "Du")! ✨\nWie fühlst du dich heute?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.top, 20)
                
                // Stimmungs-Textanzeige
                Text(Int(selectedMood).moodText)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                    .padding(.top, 5)
                    .frame(height: 40)
                
                // Der Slider
                Slider(value: $selectedMood, in: 1...5, step: 1) {
                    Text("Stimmungsregler")
                } minimumValueLabel: {
                    Text("1").font(.subheadline).foregroundColor(.gray)
                } maximumValueLabel: {
                    Text("5").font(.subheadline).foregroundColor(.gray)
                }
                .accentColor(.blue)
                .padding(.horizontal, 20)
                
                // Das optionale Tagebuch-Textfeld
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tagebucheintrag (optional)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    TextField("Was beschäftigt dich heute? Gedankengänge, Erlebnisse...", text: $journalNote, axis: .vertical)
                        .lineLimit(3...6)
                        .padding(12)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                
                // Speicher-Button
                Button(action: {
                    onSave(Int(selectedMood), journalNote)
                    journalNote = "" // Nach dem Speichern das Textfeld leeren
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
                .padding(.top, 10)
                .padding(.bottom, 30)
            }
        }
    }
}
