import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case requestFailed
    case decodingFailed
    case emptyResult
    case badStatusCode(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .requestFailed: return "Network request failed."
        case .decodingFailed: return "Failed to decode server response."
        case .emptyResult: return "No results found."
        case .badStatusCode(let code): return "Server returned status code \(code)."
        }
    }
}

final class APIClient {
    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 10
        self.session = URLSession(configuration: config)
    }

    func fetchGeocoding(city: String) async throws -> [OpenMeteoGeocodingResult] {
        var comps = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        comps?.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "6"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = comps?.url else { throw APIError.invalidURL }

        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw APIError.badStatusCode(http.statusCode)
        }

        do {
            let decoded = try JSONDecoder().decode(OpenMeteoGeocodingResponse.self, from: data)
            return decoded.results ?? []
        } catch {
            throw APIError.decodingFailed
        }
    }

    func fetchForecast(lat: Double, lon: Double, units: Units) async throws -> OpenMeteoForecastResponse {
        var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        comps?.queryItems = [
            URLQueryItem(name: "latitude", value: "\(lat)"),
            URLQueryItem(name: "longitude", value: "\(lon)"),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,apparent_temperature,wind_speed_10m,weather_code"
            ),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weather_code"),
            URLQueryItem(name: "forecast_days", value: "3"),
            URLQueryItem(name: "temperature_unit", value: units.apiTemperatureUnitParam),
            URLQueryItem(name: "wind_speed_unit", value: units.apiWindSpeedUnitParam),
            URLQueryItem(name: "timezone", value: "auto")
        ]

        guard let url = comps?.url else { throw APIError.invalidURL }

        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw APIError.badStatusCode(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(OpenMeteoForecastResponse.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }
}
