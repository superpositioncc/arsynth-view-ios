import Foundation
import SwiftUI

struct IntroductionView: View {
    @Binding var show: Bool
    @Binding var sceneDescription: SceneDescription?
	
	@State var posterImage: Image?
	
    var body: some View {
		GeometryReader { geometry in
			VStack {
				Spacer()
				ZStack() {
					ZStack {
						VisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
							.transition(.opacity)
						
						VStack(spacing: 0) {
							if (posterImage != nil) {
								SwiftUI.Color.clear
									.aspectRatio(0.704, contentMode: .fill)
									.overlay() {
										posterImage?
											.resizable()
											.aspectRatio(0.704, contentMode: .fill)
									}
									.clipped()
							}
							
							
							VStack(alignment: .leading, spacing: 0) {
								HStack(alignment: .top) {
									VStack(alignment: .leading) {
										Text(sceneDescription?.metadata.title ?? "Untitled Scene")
											.font(.title3)
											.bold()
										Text(sceneDescription?.metadata.description ?? "This scene has no description.")
											.font(.footnote)
											.lineLimit(3)
									}
									
									Spacer(minLength: 24)
									
									Button(action: {
										withAnimation(.snappy(duration: 0.5)) {
											show.toggle()
										}
									}) {
										Text("Jump in")
											.bold()
									}
									.buttonStyle(.borderedProminent)
									.buttonBorderShape(.capsule)
								}
								
								if (sceneDescription?.metadata.credit != nil) {
									Spacer(minLength: 12)
									
									Divider()
									
									Spacer(minLength: 12)
									
									Text(sceneDescription!.metadata.credit!)
										.font(.footnote)
										.opacity(0.5)
								}
							}.padding(24)
						}
					}
					.clipShape(SquircleShape(curvature: 9))
					.shadow(radius: 32, y: 16)
					.shadow(radius: 20)
				}
				.padding(6)
				.frame(width: min(500, geometry.size.width))
				.fixedSize()
			}
		}
    }
}

func base64ToImage(base64: String?) -> Image? {
	if (base64 == nil) {
		return nil
	}
	
	let data = Data(base64Encoded: base64!.replacing(/data:.*base64,/, with: ""), options: .ignoreUnknownCharacters)
	return Image(uiImage: UIImage(data: data!)!)
}

#Preview("IntroductionView") {
	struct PreviewWrapper: View {
		@State var show: Bool = true
		@State var sceneDescription: SceneDescription? = SceneDescription(
			version: 4,
			metadata: SceneMetadata(
				id: "abc",
				title: "RaveAR",
				description: "An unforgettable evening full of whimsy, music, and community.",
				poster: UIImage(named: "ExamplePoster")?.pngData()?.base64EncodedString(),
				credit: "by Timothy Adèr"
			),
			objects: [],
			venue: nil,
			textures: [],
			environment_brightness: 1.0
		)
		
//		let textureData = Data(base64Encoded: object.texture.data.replacing(/data:.*base64,/, with: ""), options: .ignoreUnknownCharacters)
//		texture = UIImage(data: textureData!)
		var body: some View {
			ZStack {
				Image("BackgroundView")
					.resizable()
					.ignoresSafeArea()
				
				ZStack(alignment: .bottom){
					VisualEffectView(effect: show ? UIBlurEffect(style: .systemMaterial) : nil)
						.zIndex(-1)
						.ignoresSafeArea()
					
					if (show) {
						IntroductionView(show: $show, sceneDescription: $sceneDescription, posterImage: base64ToImage(base64: sceneDescription?.metadata.poster)).ignoresSafeArea().transition(.move(edge: .bottom))
					}
				}
					
				VStack {
					Button(action: {
						withAnimation(.bouncy(duration: 0.5)) {
							show.toggle()
						}
					}) {
						Text("Button")
					}
					
					Spacer()
				}
			}.environment(\.colorScheme, .dark)
		}
	}
	
	return PreviewWrapper()
}

