//
//  APIverbindung.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 18.06.26.
//

import Foundation


struct WeatherResponse: Codable{
    let current: CurrentWeather
    //let temperature: Double
    //let condition: String
    
    struct CurrentWeather: Codable{
        let temperature: Double
        let weatherCode: Int
        
        enum CodingKeys: String, CodingKey{
            case temperature = "temperature_2m"
            case weatherCode = "weather_code"
        }
    }
}

struct QuoteResponse: Codable {
    let text: String
    let author: String
    
    enum CodingKeys: String, CodingKey{
        case text = "q"
        case author = "a"
    }
  }


struct ImageResponse: Codable{
    let url: String

    enum CodingKeys: String, CodingKey {
        case url = "message"
    }
}
