//
//  Netzwerkmanager.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 18.06.26.
//

import Foundation


class NetworkManager {
    
    static let shared = NetworkManager()
    private init() {}
    
    func parseWeatherCode(_ code: Int) -> String {
            switch code {
            case 0: return "Sonnig"
            case 1, 2, 3: return "Leicht bewölkt"
            case 45, 48: return "Nebelig"
            case 51, 53, 55: return "Nieselregen"
            case 61, 63, 65: return "Regen"
            case 71, 73, 75: return "Schnee"
            case 95, 96, 99: return "Gewitter"
            default: return "Wechselhaft"
            }
        }
    
    func fetchAllData() async -> (temp: Double, cond: String, quote: String, author: String, image: String) {
        
        // Standard Daten wenn keine Verbindung möglich ist
        
        var temp = 20.0
                var cond = "Unbekannt"
                var quote = "Glaube an dich selbst."
                var author = "Unbekannt"
                var image = ""
                
                // Die 3 echten Internet-Links
                let weatherURL = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&current=temperature_2m,weather_code")!
                let quoteURL = URL(string: "https://zenquotes.io/api/random")!
                let dogURL = URL(string: "https://dog.ceo/api/breeds/image/random")!
        
                do {
                            let (data, _) = try await URLSession.shared.data(from: weatherURL)
                            let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
                            temp = decoded.current.temperature
                            cond = parseWeatherCode(decoded.current.weatherCode)
                        } catch { print("Wetter-Fehler: \(error)") }
        
                do {
                            let (data, _) = try await URLSession.shared.data(from: quoteURL)
                            let decoded = try JSONDecoder().decode([QuoteResponse].self, from: data)
                            if let firstQuote = decoded.first {
                                quote = firstQuote.text
                                author = firstQuote.author
                            }
                        } catch { print("Zitat-Fehler: \(error)") }
        do{
                            let (data, _) = try await URLSession.shared.data(from: dogURL)
                            let decoded = try JSONDecoder().decode(ImageResponse.self, from: data)
                                            image = decoded.url
                    } catch { print("Bild-Fehler: \(error)") }
        
            return (temp, cond, quote, author, image)
        }
        }
    
