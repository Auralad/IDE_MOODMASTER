//
//  AuthManager.swift
//  MoodMaster
//

import SwiftUI
import CoreData
import Combine

@MainActor
class AuthManager: ObservableObject {
    @Published var currentUser: User?
    
    
    private var activeUserIDString: String {
        get {
            UserDefaults.standard.string(forKey: "activeUserID") ?? ""
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "activeUserID")
        }
    }
    
    func loadSession(context: NSManagedObjectContext) {
        guard let uuid = UUID(uuidString: activeUserIDString) else { return }
        
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", uuid as CVarArg)
        
        if let foundUser = (try? context.fetch(request))?.first {
            self.currentUser = foundUser
        }
    }
    
    func login(user: User) {
        self.currentUser = user
        self.activeUserIDString = user.id?.uuidString ?? ""
    }
    
    func logout() {
        self.currentUser = nil
        self.activeUserIDString = ""
    }
}
