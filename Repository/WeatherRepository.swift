import Foundation

final class WeatherRepository {
    private let api: APIClient
    private let cache: WeatherCache

    init(api: APIClient = APIClient(), cache: WeatherCache = WeatherCache()) {
        self.api = api
        self.cache = cache
    }

    // MARK: - Units

    func getUnits() -> Units {
        cache.loadUnits()
    }

    func setUnits(_ units: Units) {
        cache.saveUnits(units)
    }

    // MARK: - Search

    func searchCity(_ query: String) async throws -> [CitySuggestion] {
        let results = try await api.fetchGeocoding(city: query)
        return results.map {
            CitySuggestion(
                name: $0.name,
                country: $0.country,
                admin1: $0.admin1,
                latitude: $0.latitude,
                longitude: $0.longitude
            )
        }
    }

    // MARK: - Weather

    func fetchWeather(for city: CitySuggestion, units: Units) async throws -> WeatherViewData {
        let response = try await api.fetchForecast(lat: city.latitude, lon: city.longitude, units: units)

        guard let current = response.current else {
            throw APIError.emptyResult
        }

        let condition = WeatherCodeMapper.text(for: current.weather_code)
        let now = Date()

        let dailyTimes = response.daily?.time ?? []
        let dailyMax = response.daily?.temperature_2m_max ?? []
        let dailyMin = response.daily?.temperature_2m_min ?? []
        let dailyCodes = response.daily?.weather_code ?? []

        var forecast: [ForecastDay] = []
        let count = min(dailyTimes.count, dailyMax.count, dailyMin.count, dailyCodes.count)

        // FIX: daily time format is "yyyy-MM-dd"
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        dayFormatter.dateFormat = "yyyy-MM-dd"

        for i in 0..<count {
            if let date = dayFormatter.date(from: dailyTimes[i]) {
                forecast.append(
                    ForecastDay(
                        date: date,
                        minTemp: dailyMin[i],
                        maxTemp: dailyMax[i],
                        conditionText: WeatherCodeMapper.text(for: dailyCodes[i])
                    )
                )
            }
        }

        let todayMin = forecast.first?.minTemp ?? (current.temperature_2m ?? 0)
        let todayMax = forecast.first?.maxTemp ?? (current.temperature_2m ?? 0)

        let displayName = city.subtitle.isEmpty ? city.name : "\(city.name), \(city.subtitle)"

        let viewData = WeatherViewData(
            cityDisplayName: displayName,
            isOffline: false,
            lastUpdated: now,
            temperature: current.temperature_2m ?? 0,
            tempMin: todayMin,
            tempMax: todayMax,
            feelsLike: current.apparent_temperature ?? (current.temperature_2m ?? 0),
            humidity: current.relative_humidity_2m ?? 0,
            windSpeed: current.wind_speed_10m ?? 0,
            conditionText: condition,
            forecastDays: forecast
        )

        cache.saveWeather(viewData)
        return viewData
    }

    // MARK: - Offline cache

    func loadCachedWeatherAsOffline() -> WeatherViewData? {
        guard let cached = cache.loadWeather() else { return nil }
        return WeatherViewData(
            cityDisplayName: cached.cityDisplayName,
            isOffline: true,
            lastUpdated: cached.lastUpdated,
            temperature: cached.temperature,
            tempMin: cached.tempMin,
            tempMax: cached.tempMax,
            feelsLike: cached.feelsLike,
            humidity: cached.humidity,
            windSpeed: cached.windSpeed,
            conditionText: cached.conditionText,
            forecastDays: cached.forecastDays
        )
    }
}
