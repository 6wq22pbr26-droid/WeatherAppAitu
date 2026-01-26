import SwiftUI

struct WeatherScreen: View {
    let weather: WeatherViewData
    let units: Units

    private var dateFormatter: DateFormatter {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(weather.cityDisplayName)
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Last update: \(dateFormatter.string(from: weather.lastUpdated))")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if weather.isOffline {
                    Text("OFFLINE")
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(10)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("\(Int(weather.temperature.rounded()))\(units.temperatureUnitLabel) • \(weather.conditionText)")
                    .font(.title3)
                    .fontWeight(.medium)

                HStack {
                    Text("Min: \(Int(weather.tempMin.rounded()))\(units.temperatureUnitLabel)")
                    Text("Max: \(Int(weather.tempMax.rounded()))\(units.temperatureUnitLabel)")
                }
                .font(.subheadline)

                Text("Feels like: \(Int(weather.feelsLike.rounded()))\(units.temperatureUnitLabel)")
                    .font(.subheadline)

                HStack {
                    Text("Humidity: \(Int(weather.humidity.rounded()))%")
                    Spacer()
                    Text("Wind: \(Int(weather.windSpeed.rounded())) km/h")
                }
                .font(.subheadline)
            }
            .padding()
            .background(Color.secondary.opacity(0.08))
            .cornerRadius(14)

            Text("3-Day Forecast")
                .font(.headline)

            VStack(spacing: 10) {
                ForEach(weather.forecastDays) { day in
                    ForecastRow(day: day, units: units)
                }
            }

            Spacer(minLength: 4)
        }
    }
}

private struct ForecastRow: View {
    let day: ForecastDay
    let units: Units

    private var dayFormatter: DateFormatter {
        let df = DateFormatter()
        df.dateFormat = "EEE, MMM d"
        return df
    }

    var body: some View {
        HStack {
            Text(dayFormatter.string(from: day.date))
                .frame(width: 120, alignment: .leading)

            Text(day.conditionText)
                .foregroundColor(.secondary)

            Spacer()

            Text("\(Int(day.minTemp.rounded()))\(units.temperatureUnitLabel) / \(Int(day.maxTemp.rounded()))\(units.temperatureUnitLabel)")
                .fontWeight(.medium)
        }
        .font(.subheadline)
        .padding()
        .background(Color.secondary.opacity(0.06))
        .cornerRadius(12)
    }
}
