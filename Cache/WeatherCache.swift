import Foundation

final class WeatherCache {
    private let defaults: UserDefaults
    private let dataKey = "cached_weather_viewdata"
    private let unitsKey = "units_setting"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func saveWeather(_ data: WeatherViewData) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(data) {
            defaults.set(encoded, forKey: dataKey)
        }
    }

    func loadWeather() -> WeatherViewData? {
        guard let raw = defaults.data(forKey: dataKey) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(WeatherViewData.self, from: raw)
    }

    func saveUnits(_ units: Units) {
        defaults.set(units.rawValue, forKey: unitsKey)
    }

    func loadUnits() -> Units {
        let raw = defaults.string(forKey: unitsKey) ?? Units.celsius.rawValue
        return Units(rawValue: raw) ?? .celsius
    }
}
