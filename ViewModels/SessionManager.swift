import Foundation
import Combine
import FirebaseAuth

@MainActor
final class SessionManager: ObservableObject {
    @Published private(set) var uid: String?
    @Published private(set) var isSignedIn: Bool = false
    @Published var errorMessage: String?

    func ensureAnonymousSignIn() async {
        if let current = Auth.auth().currentUser {
            uid = current.uid
            isSignedIn = true
            return
        }

        do {
            let result = try await Auth.auth().signInAnonymously()
            uid = result.user.uid
            isSignedIn = true
        } catch {
            errorMessage = "Auth failed: \(error.localizedDescription)"
            isSignedIn = false
        }
    }
}
