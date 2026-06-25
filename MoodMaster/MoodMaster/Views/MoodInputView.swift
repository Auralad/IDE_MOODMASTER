//
//  MoodInputView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 25.06.26.
//

import SwiftUI

struct MoodInputView: View {
    @State private var selectMood: Int = 0
    
    var onSave: (Int) -> Void
    
    var body: some View {
        VStack(spacing: 35) {
            Spacer()
            
            Text("Hallo Marius! ✨\nWie fühlst du dich heute?")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            HStack(spacing: 15) {
                ForEach(1...5, id: \.self){ score in
                    Button(action: {
                        selectMood = score
                    }) {
                        Text("\(score)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(selectedMood == score ? .white : .primary)
                            .frame(width: 55, height: 55)
                            .background(selectedMood == score ? Color.blue : Color(.systemGray6))
                            .clipShape(Circle())
                            .shadow(color: selectedMood == score ? Color.blue.opacity(0.4) : Color.clear, radius: 5
                    }
                    .padding(.horizontal, 40)
                    Spacer()
                }
            }
        }
    }
}
