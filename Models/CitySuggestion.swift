import Foundation

struct CitySuggestion: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let country: String?
    let admin1: String?
    let latitude: Double
    let longitude: Double

    init(name: String, country: String?, admin1: String?, latitude: Double, longitude: Double) {
        self.id = UUID()
        self.name = name
        self.country = country
        self.admin1 = admin1
        self.latitude = latitude
        self.longitude = longitude
    }

    var subtitle: String {
        let parts = [admin1, country].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? "" : parts.joined(separator: ", ")
    }
}
