import Foundation
import Supabase

enum SupabaseService {
    static let client = SupabaseClient(
        supabaseURL: URL(string: "https://gbeoysvvnwgiwiiaeybm.supabase.co")!,
        supabaseKey: "sb_publishable_AM8sMUl65omFnoIOVzXphg_og0h--gV"
    )
}
