import SwiftUI
import Supabase

struct MainView: View {
	@State var client = SupabaseClient(supabaseURL: URL(string: Config.SupabaseURL)!, supabaseKey: Config.SupabaseKey, options: SupabaseClientOptions())
	@State var sceneID: String?
	@State var showID: String?
	
	@State var showQRCodeScanner: Bool = true
	
	var body: some View {
		ContentView(sceneID: $sceneID, showID: $showID, supabaseClient: $client)
			.sheet(isPresented: $showQRCodeScanner) {
				QRScannerView(sceneID: $sceneID, showID: $showID, client: $client)
					.interactiveDismissDisabled()
			}
			.onChange(of: sceneID) { value in
				showQRCodeScanner = (value == nil)
				// Get the data async
				
			}
//		else {
//			ZStack(alignment: Alignment(horizontal: .leading, vertical: .top)) {
//				ContentView(sceneID: $sceneID, supabaseClient: $client)
//				Button(action: {
//					sceneID = nil
//				}, label: {
//					Image(systemName: "arrow.backward")
//				}).buttonStyle(.bordered).padding(25)
//			}
//		}
	}
}

#Preview {
	MainView()
}
