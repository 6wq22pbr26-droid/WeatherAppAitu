# Weather App (Assignment 7)

## API
- Provider: Open-Meteo
- Geocoding endpoint: `https://geocoding-api.open-meteo.com/v1/search`
- Forecast endpoint: `https://api.open-meteo.com/v1/forecast`

## Features
- Search city with suggestions (geocoding)
- Current weather: temperature, condition, min/max, feels like, humidity, wind, last update time
- 3-day daily forecast
- Offline mode: last successful response is cached in UserDefaults and shown when network is unavailable
- Settings: Celsius/Fahrenheit

## Architecture
MVVM + Repository:
- `APIClient` handles HTTP requests
- `WeatherRepository` combines network + mapping + cache fallback
- `WeatherViewModel` manages UI state
- SwiftUI views display data

## How to run
1. Open the `.xcodeproj` in Xcode
2. Select an iOS Simulator
3. Press Run

## Offline test
1. Load a city once with internet
2. Turn off internet in simulator
3. Select a city again → app shows cached data with OFFLINE label

## Known limitations
- Weather condition text is mapped from weather codes (basic mapping)
- Unit change requires re-fetching by selecting a city again
