import Foundation
import Observation

/// Who is signed in. This is a stub so UC 3 and the other features can be built
/// now. Replace it with real authentication when UC 1 and UC 2 land
/// (the backend platform is still an open decision in the SRS).
@Observable
final class SessionStore {
    var userId: String = "dev-user"
    var isSignedIn: Bool = true
}
