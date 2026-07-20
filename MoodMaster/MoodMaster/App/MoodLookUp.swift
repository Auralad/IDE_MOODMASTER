import Foundation

extension Int {
    var moodText: String {
        switch self {
        case 1: return "Schlecht 😢"
        case 2: return "Nicht so gut 🙁"
        case 3: return "Ganz okay 😐"
        case 4: return "Gut! 🙂"
        case 5: return "Echt super! 😎"
        default: return "Ganz okay 😐"
        }
    }
}

extension Int16 {
    var moodText: String {
        Int(self).moodText
    }
}
