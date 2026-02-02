import SwiftUI

struct FavoritesView: View {
    @ObservedObject var vm: FavoritesViewModel
    let uid: String

    @State private var editNoteCity: FavoriteCity?
    @State private var editedNote: String = ""

    // stable alert binding (avoids generic Binding errors)
    private var showError: Binding<Bool> {
        Binding(
            get: { vm.errorMessage != nil },
            set: { newValue in
                if newValue == false {
                    vm.errorMessage = nil
                }
            }
        )
    }

    var body: some View {
        NavigationView {
            List {
                if vm.favorites.isEmpty {
                    Text("No favorites yet. Add a city from the Weather screen.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(vm.favorites) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.displayName)
                                .font(.headline)

                            if !item.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                Text("Note: \(item.note)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Text("Added by: \(item.createdBy)")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Text("Created: \(item.createdAt.formatted(date: .numeric, time: .shortened))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .contextMenu {
                            Button("Edit note") {
                                editNoteCity = item
                                editedNote = item.note
                            }

                            Button(role: .destructive) {
                                Task { await vm.delete(cityId: item.id, uid: uid) }
                            } label: {
                                Text("Delete")
                            }
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let id = vm.favorites[index].id
                            Task { await vm.delete(cityId: id, uid: uid) }
                        }
                    }
                }
            }
            .navigationTitle("Favorites")
            .toolbar { EditButton() }

            .alert("Error", isPresented: showError) {
                Button("OK", role: .cancel) { vm.errorMessage = nil }
            } message: {
                Text(vm.errorMessage ?? "")
            }

            .sheet(item: $editNoteCity) { city in
                NavigationView {
                    Form {
                        Section(header: Text("City")) {
                            Text(city.displayName)
                        }

                        Section(header: Text("Note")) {
                            TextField("Type note...", text: $editedNote)
                        }
                    }
                    .navigationTitle("Edit Note")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { editNoteCity = nil }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                Task {
                                    await vm.update(cityId: city.id, note: editedNote, uid: uid)
                                    editNoteCity = nil
                                }
                            }
                        }
                    }
                }
            }
        }
        .onAppear { vm.start(uid: uid) }
        .onDisappear { vm.stop() }
    }
}
