import Foundation
import Supabase

/// Public client configuration. The publishable key is intended for client apps;
/// database access must remain protected by Row Level Security policies.
enum SupabaseService {
    static let client = SupabaseClient(
        supabaseURL: URL(string: "https://ytvwiaxvzxcxqgrerrqx.supabase.co")!,
        supabaseKey: "sb_publishable_PzPTJlbVjJA_hTHxJq9OUw_Xjw5ZbPW"
    )
}
