import Foundation
import Combine


@MainActor
final class FavoritesViewModel: ObservableObject {

    @Published private(set) var favorites: [FavoriteCity] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false

    private let repo: FavoritesRepository
    private var handle: Any?
    private var currentUid: String?

    init(repo: FavoritesRepository = FavoritesRepository()) {
        self.repo = repo
    }

    func start(uid: String) {
        // avoid double observe
        if currentUid == uid { return }
        currentUid = uid

        stop()

        let dbHandle = repo.observeFavorites(uid: uid) { [weak self] items in
            self?.favorites = items
        }

        handle = dbHandle
    }

    func stop() {
        guard let uid = currentUid else { return }
        if let dbHandle = handle as? UInt {
            repo.removeObserver(uid: uid, handle: dbHandle)
        }
        handle = nil
    }

    func add(city: CitySuggestion, note: String, uid: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await repo.saveFavorite(uid: uid, city: city, note: note)
        } catch {
            errorMessage = "Failed to add favorite: \(error.localizedDescription)"
        }
    }

    func update(cityId: String, note: String, uid: String) async {
        do {
            try await repo.updateNote(uid: uid, cityId: cityId, note: note)
        } catch {
            errorMessage = "Failed to update note: \(error.localizedDescription)"
        }
    }

    func delete(cityId: String, uid: String) async {
        do {
            try await repo.deleteFavorite(uid: uid, cityId: cityId)
        } catch {
            errorMessage = "Failed to delete: \(error.localizedDescription)"
        }
    }
}
