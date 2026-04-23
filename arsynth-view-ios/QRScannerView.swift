
import SwiftUI
import Supabase
import CodeScanner

struct QRScannerView: View {
	@Binding var sceneID: String?
	@Binding var showID: String?
	@Binding var client: SupabaseClient

	var body: some View {
		VStack {
			VStack {
				Text("Let's begin").font(.largeTitle)
				Spacer().frame(height: 20)
				Text("Find the QR code and scan it to dive into this scene.").multilineTextAlignment(.center)
			}.padding(.top, 50).padding(.horizontal, 50).padding(.bottom, 25)
			
			CodeScannerView(codeTypes: [.qr], scanMode: .continuous, scanInterval: 1, shouldVibrateOnSuccess: false) { response in
				switch response {
				case .success(let result):
					if (result.string.starts(with: "\(Config.ViewerBaseURL)?id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.ViewerBaseURL)?id=".count)
						self.sceneID = String(result.string[index...])
					} else if (result.string.starts(with: "\(Config.ViewerBaseURL)/?id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.ViewerBaseURL)/?id=".count)
						self.sceneID = String(result.string[index...])
					} else if (result.string.starts(with: "\(Config.ViewerBaseURL)?show_id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.ViewerBaseURL)?show_id=".count)
						self.showID = String(result.string[index...])
					} else if (result.string.starts(with: "\(Config.ViewerBaseURL)/?show_id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.ViewerBaseURL)/?show_id=".count)
						self.showID = String(result.string[index...])
					}

						// Backwards compatibility for legacy QR codes

					else if (result.string.starts(with: "\(Config.LegacyViewerBaseURL)?id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)?id=".count)
						self.sceneID = String(result.string[index...])
					} else if (result.string.starts(with: "\(Config.LegacyViewerBaseURL)/?id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)/?id=".count)
						self.sceneID = String(result.string[index...])
					} else if (result.string.starts(with: "\(Config.LegacyViewerBaseURL)?show_id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)?show_id=".count)
						self.showID = String(result.string[index...])
					} else if (result.string.starts(with: "\(Config.LegacyViewerBaseURL)/?show_id=")) {
						UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

						let index = result.string.index(result.string.startIndex, offsetBy: "\(Config.LegacyViewerBaseURL)/?show_id=".count)
						self.showID = String(result.string[index...])
					}
				case .failure(let error):
					print(error.localizedDescription)
				}
			}.mask() {
				RoundedRectangle(cornerRadius: 25).aspectRatio(1, contentMode: .fit).padding(50)
				Spacer()
			}
		}
	}
}

#Preview {
	MainView()
}
