import Foundation
import Observation
import Supabase

/// Owns the signed-in user's Supabase session for the SwiftUI app.
@MainActor
@Observable
final class SessionStore {
    var userId = ""
    var email = ""
    var isSignedIn = false
    var isLoading = true

    func restoreSession() async {
        defer { isLoading = false }
        do {
            let session = try await SupabaseService.client.auth.session
            apply(session)
        } catch {
            isSignedIn = false
            userId = ""
            email = ""
        }
    }

    /// Returns false when Supabase created the account but requires email confirmation.
    func createAccount(email: String, password: String) async throws -> Bool {
        let response = try await SupabaseService.client.auth.signUp(email: email, password: password)
        guard let session = response.session else { return false }
        apply(session)
        return true
    }

    func signIn(email: String, password: String) async throws {
        let session = try await SupabaseService.client.auth.signIn(email: email, password: password)
        apply(session)
    }

    func signOut() async throws {
        try await SupabaseService.client.auth.signOut()
        isSignedIn = false
        userId = ""
        email = ""
    }

    private func apply(_ session: Session) {
        userId = session.user.id.uuidString
        email = session.user.email ?? ""
        isSignedIn = true
    }
}
