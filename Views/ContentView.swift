import SwiftUI

struct ContentView: View {

    @StateObject private var weatherVM = WeatherViewModel()
    @StateObject private var session = SessionManager()
    @StateObject private var favoritesVM = FavoritesViewModel()

    @State private var showSettings = false
    @State private var showFavorites = false
    @State private var favoriteNote = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {

                // Auth status (small and simple)
                if let uid = session.uid {
                    Text("Signed in (Anonymous). UID: \(uid)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                } else if let msg = session.errorMessage {
                    Text(msg)
                        .font(.caption2)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                // Search UI
                HStack(spacing: 8) {
                    TextField("Search city...", text: $weatherVM.query)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.words)

                    Button("Search") {
                        Task { await weatherVM.search() }
                    }
                }
                .padding(.horizontal)

                if weatherVM.isLoading {
                    ProgressView("Loading...")
                        .padding(.top, 8)
                }

                if let msg = weatherVM.errorMessage {
                    Text(msg)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                // Suggestions list
                if !weatherVM.suggestions.isEmpty {
                    List {
                        ForEach(weatherVM.suggestions) { city in
                            VStack(alignment: .leading) {
                                Text(city.name).font(.headline)
                                if !city.subtitle.isEmpty {
                                    Text(city.subtitle)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                Task { await weatherVM.selectCity(city) }
                            }
                        }
                    }
                    .listStyle(.plain)
                } else {

                    // Weather UI
                    if let weather = weatherVM.weather {
                        if let selectedCity = weatherVM.selectedCity, let uid = session.uid {

                            // Add to favorites area
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Add note (optional)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                TextField("Example: bring jacket in winter", text: $favoriteNote)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())

                                Button("Add to Favorites") {
                                    Task {
                                        await favoritesVM.add(city: selectedCity, note: favoriteNote, uid: uid)
                                        favoriteNote = ""
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }

                        WeatherScreen(weather: weather, units: weatherVM.units)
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
                ToolbarItemGroup(placement: .navigationBarTrailing) {

                    Button {
                        showFavorites = true
                    } label: {
                        Image(systemName: "heart")
                    }

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(units: weatherVM.units) { newUnits in
                    weatherVM.updateUnits(newUnits)
                }
            }
            .sheet(isPresented: $showFavorites) {
                if let uid = session.uid {
                    FavoritesView(vm: favoritesVM, uid: uid)
                } else {
                    Text("Signing in...")
                        .padding()
                }
            }
        }
        .task {
            await session.ensureAnonymousSignIn()
        }
    }
}
