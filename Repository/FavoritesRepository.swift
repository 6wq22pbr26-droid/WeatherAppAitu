import Foundation
import FirebaseDatabase

final class FavoritesRepository {

    private let db = Database.database().reference()

    private func favoritesPath(uid: String) -> DatabaseReference {
        db.child("favorites").child(uid)
    }

    // Generate a stable city id from lat/lon (same city = same id)
    func makeCityId(latitude: Double, longitude: Double) -> String {
        let lat = String(format: "%.4f", latitude).replacingOccurrences(of: ".", with: "_")
        let lon = String(format: "%.4f", longitude).replacingOccurrences(of: ".", with: "_")
        return "\(lat)_\(lon)"
    }

    // CREATE / UPSERT
    func saveFavorite(uid: String, city: CitySuggestion, note: String) async throws {
        let id = makeCityId(latitude: city.latitude, longitude: city.longitude)

        let payload: [String: Any] = [
            "name": city.name,
            "subtitle": city.subtitle,
            "latitude": city.latitude,
            "longitude": city.longitude,
            "note": note,
            "createdAt": ServerValue.timestamp(),   // ms
            "createdBy": uid
        ]

        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            favoritesPath(uid: uid).child(id).setValue(payload) { error, _ in
                if let error = error {
                    cont.resume(throwing: error)
                } else {
                    cont.resume(returning: ())
                }
            }
        }
    }

    // UPDATE note
    func updateNote(uid: String, cityId: String, note: String) async throws {
        let patch: [String: Any] = [
            "note": note
        ]

        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            favoritesPath(uid: uid).child(cityId).updateChildValues(patch) { error, _ in
                if let error = error {
                    cont.resume(throwing: error)
                } else {
                    cont.resume(returning: ())
                }
            }
        }
    }

    // DELETE
    func deleteFavorite(uid: String, cityId: String) async throws {
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            favoritesPath(uid: uid).child(cityId).removeValue { error, _ in
                if let error = error {
                    cont.resume(throwing: error)
                } else {
                    cont.resume(returning: ())
                }
            }
        }
    }

    // REAL-TIME LISTENER (Read + real-time updates)
    func observeFavorites(uid: String, onChange: @escaping ([FavoriteCity]) -> Void) -> DatabaseHandle {
        let ref = favoritesPath(uid: uid)

        let handle = ref.observe(.value) { snapshot in
            var items: [FavoriteCity] = []

            for child in snapshot.children {
                guard
                    let snap = child as? DataSnapshot,
                    let dict = snap.value as? [String: Any],
                    let model = FavoriteCity.fromDict(id: snap.key, dict: dict)
                else { continue }
                items.append(model)
            }

            items.sort { $0.createdAtMs > $1.createdAtMs }
            onChange(items)
        }

        return handle
    }

    func removeObserver(uid: String, handle: DatabaseHandle) {
        favoritesPath(uid: uid).removeObserver(withHandle: handle)
    }
}
