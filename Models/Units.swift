import Foundation

enum Units: String, CaseIterable, Identifiable, Codable {
    case celsius
    case fahrenheit

    var id: String { rawValue }

    var temperatureUnitLabel: String {
        switch self {
        case .celsius: return "°C"
        case .fahrenheit: return "°F"
        }
    }

    var apiTemperatureUnitParam: String {
        switch self {
        case .celsius: return "celsius"
        case .fahrenheit: return "fahrenheit"
        }
    }

    var apiWindSpeedUnitParam: String {
        // Keep wind speed consistent and simple; you can change if needed.
        return "kmh"
    }
}
