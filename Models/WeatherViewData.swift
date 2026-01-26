import Foundation

struct WeatherViewData: Codable {
    let cityDisplayName: String
    let isOffline: Bool
    let lastUpdated: Date

    let temperature: Double
    let tempMin: Double
    let tempMax: Double
    let feelsLike: Double

    let humidity: Double
    let windSpeed: Double
    let conditionText: String

    let forecastDays: [ForecastDay]
}

struct ForecastDay: Identifiable, Codable {
    let id: UUID
    let date: Date
    let minTemp: Double
    let maxTemp: Double
    let conditionText: String

    init(date: Date, minTemp: Double, maxTemp: Double, conditionText: String) {
        self.id = UUID()
        self.date = date
        self.minTemp = minTemp
        self.maxTemp = maxTemp
        self.conditionText = conditionText
    }
}
