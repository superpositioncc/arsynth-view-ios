
import Foundation
import QuickLookThumbnailing
import LinkPresentation
import QuickLook
import UIKit

private class WarmupQLDataSource: NSObject, QLPreviewControllerDataSource {
    let url: URL
    init(url: URL) { self.url = url }
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        return url as NSURL
    }
}

struct SandboxWarmup {

    private static var warmupDataSource: WarmupQLDataSource?

    static func triggerBackgroundTimeoutCache() {
        let dummyURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("warmup_dummy.mov")
        try? Data([0x00]).write(to: dummyURL)

        // Hit QLThumbnail and LPMetadataProvider walls in background
        DispatchQueue.global(qos: .utility).async {
            let qlRequest = QLThumbnailGenerator.Request(
                fileAt: dummyURL,
                size: CGSize(width: 1, height: 1),
                scale: 1,
                representationTypes: .thumbnail
            )
            QLThumbnailGenerator.shared.generateBestRepresentation(for: qlRequest) { _, _ in
                print("🔥 QuickLook sandbox wall hit and cached.")
            }

            let metadataProvider = LPMetadataProvider()
            metadataProvider.timeout = 16.0
            metadataProvider.startFetchingMetadata(for: dummyURL) { _, _ in
                print("🔥 LaunchServices sandbox wall hit and cached.")
            }
        }

        // Present QLPreviewController on an invisible window, then chain into
        // UIActivityViewController — each hits a different LSBindingEvaluator
        // XPC path, so both need to be primed separately.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }

            let qlWindow = SandboxWarmup.makeInvisibleWindow(scene: scene)
            let qlRoot = UIViewController()
            qlWindow.rootViewController = qlRoot

            let dataSource = WarmupQLDataSource(url: dummyURL)
            warmupDataSource = dataSource

            let qlVC = QLPreviewController()
            qlVC.dataSource = dataSource

            qlRoot.present(qlVC, animated: false) {
                print("🔥 QLPreviewController warmup presented — QL path cached.")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    qlRoot.dismiss(animated: false) {
                        qlWindow.isHidden = true
                        warmupDataSource = nil

                        // Now warm up UIActivityViewController (different XPC path)
                        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
                        let shareWindow = SandboxWarmup.makeInvisibleWindow(scene: scene)
                        let shareRoot = UIViewController()
                        shareWindow.rootViewController = shareRoot

                        let activityVC = UIActivityViewController(activityItems: [dummyURL], applicationActivities: nil)
                        shareRoot.present(activityVC, animated: false) {
                            print("🔥 UIActivityViewController warmup presented — share sheet path cached.")
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                activityVC.dismiss(animated: false) {
                                    shareWindow.isHidden = true
                                    try? FileManager.default.removeItem(at: dummyURL)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private static func makeInvisibleWindow(scene: UIWindowScene) -> UIWindow {
        let window = UIWindow(windowScene: scene)
        window.alpha = 0
        window.isUserInteractionEnabled = false
        window.windowLevel = UIWindow.Level.normal - 1
        window.isHidden = false
        return window
    }
}
