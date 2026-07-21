//
//  LoginView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 21.07.26.
//

import SwiftUI
import CoreData

struct LoginView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var authManager: AuthManager
    
    @State private var name: String = ""
    @State private var pin: String = ""
    @State private var isRegistering = false
    @State private var errorMessage: String?
    
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \User.name, ascending: true)])
    private var allUsers: FetchedResults<User>
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {
                Spacer()
                
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                
                Text(isRegistering ? "Neues Profil erstellen" : "Willkommen zurück")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack(spacing: 15) {
                    TextField("Dein Name / Benutzername", text: $name)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.words)
                    
                    SecureField("4-stellige PIN / Passwort", text: $pin)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                }
                .padding(.horizontal, 30)
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                Button(action: handleAuth) {
                    Text(isRegistering ? "Profil erstellen" : "Anmelden")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 30)
                
                Button(action: {
                    isRegistering.toggle()
                    errorMessage = nil
                }) {
                    Text(isRegistering ? "Bereits ein Profil? Hier anmelden" : "Neues Profil erstellen")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding()
        }
    }
    
    private func handleAuth() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty, !pin.isEmpty else {
            errorMessage = "Bitte Name und PIN ausfüllen."
            return
        }
        
        if isRegistering {
            if allUsers.contains(where: { $0.name?.lowercased() == trimmedName.lowercased() }) {
                errorMessage = "Dieser Name existiert bereits."
                return
            }
            
            let newUser = User(context: viewContext)
            newUser.id = UUID()
            newUser.name = trimmedName
            newUser.pin = pin
            
           
            assignOrphanEntries(to: newUser)
            
            try? viewContext.save()
            authManager.login(user: newUser)
            
        } else {
            if let user = allUsers.first(where: { $0.name?.lowercased() == trimmedName.lowercased() && $0.pin == pin }) {
                authManager.login(user: user)
            } else {
                errorMessage = "Name oder PIN falsch."
            }
        }
    }
    
   
    private func assignOrphanEntries(to user: User) {
        let fetchRequest: NSFetchRequest<MoodEntry> = MoodEntry.fetchRequest()
        // Findet alle Einträge, die noch keinen User haben
        fetchRequest.predicate = NSPredicate(format: "user == nil")
        
        if let orphanEntries = try? viewContext.fetch(fetchRequest) {
            for entry in orphanEntries {
                entry.user = user
            }
        }
    }
}
