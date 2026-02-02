import Foundation
import Combine

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var suggestions: [CitySuggestion] = []
    @Published var weather: WeatherViewData?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var units: Units
    @Published var selectedCity: CitySuggestion?
    
    private let repo: WeatherRepository
    
    init(repo: WeatherRepository = WeatherRepository()) {
        self.repo = repo
        self.units = repo.getUnits()
    }
    
    func updateUnits(_ newUnits: Units) {
        units = newUnits
        repo.setUnits(newUnits)
    }
    
    func search() async {
        errorMessage = nil
        suggestions = []
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmed.isEmpty else {
            errorMessage = "Please enter a city name."
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let results = try await repo.searchCity(trimmed)
            if results.isEmpty {
                errorMessage = "City not found. Try another name."
            } else {
                suggestions = results
            }
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Something went wrong."
        }
    }
    
    func selectCity(_ city: CitySuggestion) async {
        selectedCity = city
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        
        // Hide the list and keep a clean UI after selecting a city
        suggestions = []
        query = city.name
        
        do {
            let fresh = try await repo.fetchWeather(for: city, units: units)
            weather = fresh
        } catch {
            if let cached = repo.loadCachedWeatherAsOffline() {
                weather = cached
                errorMessage = "No internet. Showing cached data."
            } else {
                weather = nil
                errorMessage = "Failed to load weather. Check internet and try again."
            }
        }
    }
}
