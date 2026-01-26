import Foundation

// MARK: - Geocoding DTO

struct OpenMeteoGeocodingResponse: Codable {
    let results: [OpenMeteoGeocodingResult]?
}

struct OpenMeteoGeocodingResult: Codable {
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String?
}

// MARK: - Forecast DTO

struct OpenMeteoForecastResponse: Codable {
    let latitude: Double
    let longitude: Double
    let current: OpenMeteoCurrent?
    let hourly: OpenMeteoHourly?
    let daily: OpenMeteoDaily?
}

struct OpenMeteoCurrent: Codable {
    let time: String
    let temperature_2m: Double?
    let relative_humidity_2m: Double?
    let apparent_temperature: Double?
    let wind_speed_10m: Double?
    let weather_code: Int?
}

struct OpenMeteoHourly: Codable {
    let time: [String]?
    let relative_humidity_2m: [Double]?
}

struct OpenMeteoDaily: Codable {
    let time: [String]?
    let temperature_2m_max: [Double]?
    let temperature_2m_min: [Double]?
    let weather_code: [Int]?
}
