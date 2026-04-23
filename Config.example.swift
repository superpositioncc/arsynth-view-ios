import Foundation

// Copy this file to arsynth-view-ios/Config.swift and fill in your values.
// Supabase credentials: Settings → API → Project URL and anon/public key.
// ViewerBaseURL: the base URL of your web viewer (used to parse QR codes).
// LegacyViewerBaseURL: set to a legacy domain if you have old QR codes to support, otherwise same as ViewerBaseURL.
struct Config {
    static let SupabaseURL = "https://your-project.supabase.co"
	static let SupabaseKey = "your-anon-key"
	static let ViewerBaseURL = "https://your-viewer-domain.example.com"
	static let LegacyViewerBaseURL = "https://your-viewer-domain.example.com"
}
