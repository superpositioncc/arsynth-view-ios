import Foundation
import ARKit
import SwiftUI
import CoreLocation
import SCNRecorder

func UIColorFromRGB(rgbValue: Int) -> UIColor {
	let red = (CGFloat) ((rgbValue & 0xFF0000) >> 16) / 255.0
	let green = (CGFloat) ((rgbValue & 0xFF00) >> 8) / 255.0
	let blue = (CGFloat) (rgbValue & 0xFF) / 255.0
						
	return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
}

func InvertImage(original: UIImage) -> UIImage {
	let image = CIImage(cgImage: original.cgImage!)
	let filter = CIFilter(name: "CIColorInvert")
	
	filter?.setDefaults()
	filter?.setValue(image, forKey: kCIInputImageKey)
	
	let context = CIContext(options: nil)
	let imageRef = context.createCGImage(filter!.outputImage!, from: image.extent)
	
	return UIImage(cgImage: imageRef!)
}

struct ARViewIndicator: UIViewControllerRepresentable {
    typealias UIViewControllerType = ARView
	
	@Binding public var sceneDescription: SceneDescription?
	static var arView: ARView?
    
    func makeUIViewController(context: Context) -> ARView {
		ARViewIndicator.arView = ARView()
		return ARViewIndicator.arView!
    }
	
    func updateUIViewController(_ uiViewController: ARView, context: UIViewControllerRepresentableContext<ARViewIndicator>) {
		if (sceneDescription != nil) {
			uiViewController.loadScene(sceneDescription: sceneDescription!)
		}
    }
	
	public func tapped(x: CGFloat, y: CGFloat) {
		print(x, y);
		
		let hits = ARViewIndicator.arView!.arView.hitTest(CGPoint(x: x, y: y), options: nil)
		
		if (hits.count > 0) {
			// get the SceneObject
			let object = ARViewIndicator.arView!.objects.first(where: { $0.node == hits[0].node })?.object
			
			if (object != nil && object?.action != nil && object?.action?.type == .HYPERLINK) {
				let url = URL(string: object!.action!.target)
				if (url != nil) {
					UIApplication.shared.open(url!)
				}
			}
		}
	}
}

class ARView: UIViewController {
	public var objects: [(object: SceneObject, node: SCNNode)] = []
	public var orientation: Float = 0.0
	let locationManager = CLLocationManager()
	var wantsHeading = false
	private var dimNode: SCNNode?
	
    var arView: ARSCNView {
        return self.view as! ARSCNView
    }
    
    override func loadView() {
		locationManager.requestWhenInUseAuthorization()
		
        self.view = ARSCNView(frame: .zero)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        arView.scene = SCNScene()
        try? arView.prepareForRecording()
    }
	
	func loadScene(sceneDescription: SceneDescription) {
		orientation = (sceneDescription.venue?.orientation ?? 0.0) / 180.0 * .pi
		
		wantsHeading = sceneDescription.venue != nil

		dimNode?.opacity = CGFloat(1.0 - sceneDescription.environment_brightness)

		let scene = arView.scene
		
		objects.forEach() { plane in
			plane.node.removeFromParentNode()
		}
		
		objects.removeAll()
		
		let textureMap = Dictionary(uniqueKeysWithValues: sceneDescription.textures.map { ($0.id, $0) })

		sceneDescription.objects.forEach() { object in
			let geometry = SCNPlane(width: 1, height: 1)
			let material = SCNMaterial()
			material.lightingModel = .constant
			material.isDoubleSided = true

			let asset = textureMap[object.texture.reference]

			if (asset?.type == .VIDEO) {
				let assetData = asset?.data ?? ""
				if (assetData.count > 0) {
					let videoData = Data(base64Encoded: assetData.replacing(/data:.*base64,/, with: ""), options: .ignoreUnknownCharacters)
					let randomName = UUID().uuidString
					let tempURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(randomName).appendingPathExtension("mp4")

					try! videoData!.write(to: tempURL)

					let videoPlayer = AVPlayer(url: tempURL)
					videoPlayer.play()

					NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: videoPlayer.currentItem, queue: nil) { notification in
						videoPlayer.seek(to: .zero)
						videoPlayer.play()
					}

					material.diffuse.contents = videoPlayer
				}

			} else {
				var texture: UIImage? = nil
				var textureIsValid = false

				let assetData = asset?.data ?? ""
				if (assetData.count > 0) {
					let textureData = Data(base64Encoded: assetData.replacing(/data:.*base64,/, with: ""), options: .ignoreUnknownCharacters)
					texture = UIImage(data: textureData!)

					if (object.texture.mode == .MASK) {
						texture = InvertImage(original: texture!)
					}

					textureIsValid = true
				}

				if (object.texture.mode == .IMAGE) {
					material.diffuse.contents = textureIsValid ? texture : UIColor.white
				} else {
					material.diffuse.contents = UIColor(red: CGFloat(object.texture.color.r), green: CGFloat(object.texture.color.g), blue: CGFloat(object.texture.color.b), alpha: 1.0);
					material.transparent.contents = textureIsValid ? texture: UIColor.white
					material.transparencyMode = .rgbZero
				}
			}
			
			
			
			//				if (alphaTexture != nil) {
			//					material.transparencyMode = .rgbZero
			//					material.transparent.contents = alphaTexture
			//				}
			
			geometry.materials = [material]
			
			let node = SCNNode(geometry: geometry)
			node.position = SCNVector3(x: 0, y: 0, z: 0)
			node.eulerAngles = SCNVector3(x: 0, y: 0, z: 0)
			node.scale = SCNVector3(x: 0, y: 0, z: 0)
			
			scene.rootNode.addChildNode(node)
			objects.append((object, node))
		}
	}
	
	@objc func loop() {
		let time = Date.timeIntervalSinceReferenceDate
		
		let currentAlignmentMode = arView.session.configuration?.worldAlignment
		let targetAlignmentMode = wantsHeading ? ARConfiguration.WorldAlignment.gravityAndHeading : ARConfiguration.WorldAlignment.gravity
		
		if (currentAlignmentMode != targetAlignmentMode) {
			if (targetAlignmentMode == .gravity) {
				alignWithHeading(align: false)
			} else {
				let hasPermission = locationManager.authorizationStatus == .authorizedAlways || locationManager.authorizationStatus == .authorizedWhenInUse
				
				if (hasPermission) {
					alignWithHeading(align: true)
				}
			}
		}
		
		objects.forEach() { pair in
			if (pair.object.texture.opacity != nil) {
				var opacity = min(max(pair.object.texture.opacity!.value, 0.0), 1.0)
				
				if let driver: Driver = pair.object.texture.opacity!.driver {
					if let driverMethod = Drivers[driver.type] {
						opacity += driverMethod(driver, time).x
					}
				}
				
				opacity = min(max(opacity, 0.0), 1.0)
				
				pair.node.opacity = CGFloat(opacity)
			}
			
			var matrix: OCTMatrix = OCTMatrix.multiply(a: OCTMatrix.makeIdentity(), b: OCTMatrix.makeEuler(x: 0, y: -orientation, z: 0))
			
			for transform in pair.object.transforms {
				var driverValue = OCTVector3(x: 0, y: 0, z: 0)
				
				if let driver: Driver = transform.driver {
					if let driverMethod = Drivers[driver.type] {
						driverValue = driverMethod(driver, time)
					}
				}
				
				switch (transform.type) {
				case .TRANSLATE:
					matrix = OCTMatrix.multiply(a: matrix, b:
													OCTMatrix.makeTranslation(x: transform.x + driverValue.x, y: transform.y + driverValue.y, z: transform.z + driverValue.z)
					)
					break
				case .ROTATE:
					matrix = OCTMatrix.multiply(a: matrix, b:
													OCTMatrix.makeEuler(x: transform.x + driverValue.x, y: transform.y + driverValue.y, z: transform.z + driverValue.z)
					)
					break
				case .SCALE:
					matrix = OCTMatrix.multiply(a: matrix, b:
													OCTMatrix.makeScale(x: transform.x + driverValue.x, y: transform.y + driverValue.y, z: transform.z + driverValue.z)
					)
					break
				}
			}
			
			pair.node.transform.m11 = matrix[0]
			pair.node.transform.m12 = matrix[1]
			pair.node.transform.m13 = matrix[2]
			pair.node.transform.m14 = matrix[3]
			
			pair.node.transform.m21 = matrix[4]
			pair.node.transform.m22 = matrix[5]
			pair.node.transform.m23 = matrix[6]
			pair.node.transform.m24 = matrix[7]
			
			pair.node.transform.m31 = matrix[8]
			pair.node.transform.m32 = matrix[9]
			pair.node.transform.m33 = matrix[10]
			pair.node.transform.m34 = matrix[11]
			
			pair.node.transform.m41 = matrix[12]
			pair.node.transform.m42 = matrix[13]
			pair.node.transform.m43 = matrix[14]
			pair.node.transform.m44 = matrix[15]
		}
	}
	
	func alignWithHeading(align: Bool) {
		let configuration = ARWorldTrackingConfiguration()
		configuration.worldAlignment = align ? .gravityAndHeading : .gravity
		configuration.providesAudioData = true

		arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
	}
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        let configuration = ARWorldTrackingConfiguration()
		configuration.worldAlignment = .gravity
		configuration.providesAudioData = true

        arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        
        arView.automaticallyUpdatesLighting = true
        arView.rendersCameraGrain = true
        arView.rendersMotionBlur = true
//        arView.delegate = self

		if dimNode == nil {
			let dimGeometry = SCNPlane(width: 200, height: 200)
			let dimMaterial = SCNMaterial()
			dimMaterial.diffuse.contents = UIColor.black
			dimMaterial.lightingModel = .constant
			dimMaterial.writesToDepthBuffer = false
			dimMaterial.isDoubleSided = true
			dimGeometry.materials = [dimMaterial]
			let node = SCNNode(geometry: dimGeometry)
			node.renderingOrder = -1
			node.position = SCNVector3(0, 0, -50)
			node.opacity = 0
			dimNode = node
			arView.pointOfView?.addChildNode(node)
		}

		let updater = CADisplayLink(target: self, selector: #selector(self.loop))
		updater.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
		updater.add(to: .current, forMode: .common)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        arView.session.pause()
    }
}
