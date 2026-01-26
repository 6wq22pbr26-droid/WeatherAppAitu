import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var vm = WeatherViewModel()
    @State private var showSettings = false

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {

                // Search bar
                HStack(spacing: 8) {
                    TextField("Search city...", text: $vm.query)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.words)

                    Button("Search") {
                        // Hide keyboard (helps with tapping list)
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                        to: nil, from: nil, for: nil)
                        Task { await vm.search() }
                    }
                }
                .padding(.horizontal)

                // Loading
                if vm.isLoading {
                    ProgressView("Loading...")
                        .padding(.top, 8)
                }

                // Error message
                if let msg = vm.errorMessage {
                    Text(msg)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                // Suggestions or Weather result
                if !vm.suggestions.isEmpty {
                    List {
                        ForEach(vm.suggestions) { city in
                            VStack(alignment: .leading) {
                                Text(city.name).font(.headline)
                                if !city.subtitle.isEmpty {
                                    Text(city.subtitle)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .contentShape(Rectangle()) // whole row tappable
                            .onTapGesture {
                                // Hide keyboard before opening weather
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                                to: nil, from: nil, for: nil)
                                Task { await vm.selectCity(city) }
                            }
                        }
                    }
                    .listStyle(.plain)

                } else {
                    if let weather = vm.weather {
                        WeatherScreen(weather: weather, units: vm.units)
                            .padding(.horizontal)
                    } else {
                        Spacer()
                        Text("Search for a city to see weather.")
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Weather")
            .toolbar {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gear")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(units: vm.units) { newUnits in
                    vm.updateUnits(newUnits)
                }
            }
        }
    }
}
