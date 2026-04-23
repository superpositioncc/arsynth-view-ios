import Foundation
import SwiftUI

struct VisualEffectView: UIViewRepresentable {
	var effect: UIVisualEffect?
	
	func makeUIView(context: UIViewRepresentableContext<Self>) -> UIVisualEffectView { UIVisualEffectView() }
	func updateUIView(_ uiView: UIVisualEffectView, context: UIViewRepresentableContext<Self>) {
		UIView.animate(withDuration: 0.5) {
			uiView.effect = effect
		}
	}
}
