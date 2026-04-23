import SwiftUI
import Supabase

@main
struct arsynth_view_iosApp: App {
	@State var client = SupabaseClient(supabaseURL: URL(string: Config.SupabaseURL)!, supabaseKey: Config.SupabaseKey, options: SupabaseClientOptions())
	@State var sceneID: String?
	@State var showID: String?
	@State var showQRCodeScanner: Bool = true
	
	var body: some Scene {
		WindowGroup {
			if (showQRCodeScanner) {
				QRScannerView(sceneID: $sceneID, showID: $showID, client: $client)
					.onChange(of: sceneID) { value in
						showQRCodeScanner = (value == nil)
					}
					.onChange(of: showID) { value in
						showQRCodeScanner = (value == nil)
					}
			} else {
				ContentView(sceneID: $sceneID, showID: $showID, supabaseClient: $client)
			}
		}
	}
}
