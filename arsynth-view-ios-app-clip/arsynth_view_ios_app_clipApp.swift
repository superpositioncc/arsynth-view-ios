import SwiftUI
import Supabase

@main
struct arsynth_view_ios_app_clipApp: App {
	@State var client = SupabaseClient(supabaseURL: URL(string: Config.SupabaseURL)!, supabaseKey: Config.SupabaseKey, options: SupabaseClientOptions())
	@State var sceneID: String?
	@State var showID: String?
	@State var showQRCodeScanner: Bool = false
	
	init() {
		print("Warming up background timeout cache...")
		SandboxWarmup.triggerBackgroundTimeoutCache()
	}
	
    var body: some Scene {
        WindowGroup {
			ZStack {
				if (sceneID != nil || showID != nil) {
					ContentView(sceneID: $sceneID, showID: $showID, supabaseClient: $client)
				} else if (showQRCodeScanner) {
					QRScannerView(sceneID: $sceneID, showID: $showID, client: $client)
				}
			}
			.onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { userActivity in
				guard let result = userActivity.webpageURL?.absoluteString else {
					return
				}

				if (result.starts(with: "\(Config.ViewerBaseURL)?id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.ViewerBaseURL)?id=".count)
					sceneID = String(result[index...])
				} else if (result.starts(with: "\(Config.ViewerBaseURL)/?id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.ViewerBaseURL)/?id=".count)
					sceneID = String(result[index...])
				} else if (result.starts(with: "\(Config.ViewerBaseURL)?show_id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.ViewerBaseURL)?show_id=".count)
					showID = String(result[index...])
				} else if (result.starts(with: "\(Config.ViewerBaseURL)/?show_id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.ViewerBaseURL)/?show_id=".count)
					showID = String(result[index...])
				}
				// Backwards compatibility for legacy QR codes
				else if (result.starts(with: "\(Config.LegacyViewerBaseURL)?id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)?id=".count)
					sceneID = String(result[index...])
				} else if (result.starts(with: "\(Config.LegacyViewerBaseURL)/?id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)/?id=".count)
					sceneID = String(result[index...])
				} else if (result.starts(with: "\(Config.LegacyViewerBaseURL)?show_id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)?show_id=".count)
					showID = String(result[index...])
				} else if (result.starts(with: "\(Config.LegacyViewerBaseURL)/?show_id=")) {
					let index = result.index(result.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)/?show_id=".count)
					showID = String(result[index...])
				}
				
				else {
					showQRCodeScanner = true
				}
			}
        }
    }
}
