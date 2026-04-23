import SwiftUI
import SceneKit
import Supabase

class RecordingCoordinator: ObservableObject, ARRecordingManagerDelegate {
	@Published var recordingSeconds: Int = 0
	@Published var isRecording: Bool = false
	@Published var errorMessage: String?

	let recordingManager = ARRecordingManager()

	init() {
		recordingManager.delegate = self
	}

	func recordingDidStart() {
		isRecording = true
		recordingSeconds = 0
	}

	func recordingDidStop(outputURL: URL) {
		isRecording = false
		DispatchQueue.main.async {
			let vc = UIActivityViewController(activityItems: [outputURL], applicationActivities: nil)
			if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
			   let rootVC = windowScene.windows.first?.rootViewController {
				var topVC = rootVC
				while let presented = topVC.presentedViewController {
					topVC = presented
				}
				topVC.present(vc, animated: true)
			}
		}
	}

	func recordingDidFail(error: Error) {
		isRecording = false
		DispatchQueue.main.async {
			self.errorMessage = error.localizedDescription
			DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
				self.errorMessage = nil
			}
		}
	}

	func recordingTimeDidUpdate(seconds: Int) {
		DispatchQueue.main.async {
			self.recordingSeconds = seconds
		}
	}
}

struct ContentView: View {
	@State private var showIntroduction = false
	@State private var showLoading = true
	@State private var blockScene = true
	@State private var sceneDescription: SceneDescription? = nil
	@StateObject private var recordingCoordinator = RecordingCoordinator()
	
	@Binding public var sceneID: String?
	@Binding public var showID: String?
	@Binding public var supabaseClient: SupabaseClient
	
	@State var intervalTimer: Timer?
	
	@State var progress: Double = 0.0
	@State var observation: NSKeyValueObservation?
	
	var body: some View {
		GeometryReader { geometry in
			ZStack {
				let arView = ARViewIndicator(sceneDescription: $sceneDescription)
					
				arView
					.ignoresSafeArea(.all)
					.zIndex(1)
					.onTapGesture { tap in
						arView.tapped(x: tap.x, y: tap.y)
					}

				// Recording UI overlay (visible when AR scene is active)
				if !blockScene && !showLoading && !showIntroduction {
					ZStack {
						// Recording indicator at top (visible during recording)
						if recordingCoordinator.isRecording {
							VStack {
								RecordingIndicatorView(seconds: recordingCoordinator.recordingSeconds)
									.padding(.top, 60)
								Spacer()
							}
							.transition(.opacity)
						}

						// Error message
						if let errorMessage = recordingCoordinator.errorMessage {
							VStack {
								HStack(spacing: 8) {
									Image(systemName: "xmark.circle.fill")
										.foregroundColor(.red)
									Text(errorMessage)
										.font(.system(size: 15, weight: .medium))
										.foregroundColor(.white)
								}
								.padding(.horizontal, 16)
								.padding(.vertical, 10)
								.background(.ultraThinMaterial, in: Capsule())
								.padding(.top, 60)
								Spacer()
							}
							.transition(.opacity)
						}

						// Bottom buttons
						VStack {
							Spacer()
							if !recordingCoordinator.isRecording {
								// Normal record button
								RecordButton(onTap: {
									recordingCoordinator.recordingManager.startRecording()
								})
								.padding(.bottom, 40)
								.transition(.scale.combined(with: .opacity))
							} else {
								// Minimal stop button during recording
								Button(action: {
									recordingCoordinator.recordingManager.stopRecording()
								}) {
									ZStack {
										Circle()
											.fill(.ultraThinMaterial)
											.frame(width: 60, height: 60)
										RoundedRectangle(cornerRadius: 4)
											.fill(SwiftUI.Color.red)
											.frame(width: 22, height: 22)
									}
								}
								.padding(.bottom, 40)
								.transition(.scale.combined(with: .opacity))
							}
						}
					}
					.zIndex(5)
					.animation(.easeInOut(duration: 0.2), value: recordingCoordinator.isRecording)
					.animation(.easeInOut(duration: 0.2), value: recordingCoordinator.errorMessage)
				}

				// Should pass touches to ARView
				VisualEffectView(effect: blockScene ? UIBlurEffect(style: .systemMaterial) : nil)
					.zIndex(2)
					.ignoresSafeArea()
					.allowsHitTesting(false)
					
				
				if (sceneID == nil) {
					VStack {
						Spacer()
						ZStack() {
							ZStack {
								VisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
									.transition(.opacity)
								
								VStack(spacing: 0) {
									VStack(alignment: .leading) {
										Text("Welcome")
											.font(.title3)
											.bold()
										Text("Please wait while the experience is being downloaded.")
											.font(.footnote)
										Spacer(minLength: 24)
										ProgressView(value: 0)
										Spacer(minLength: 12)
										
										Divider()
										
										Spacer(minLength: 12)
										
										Text("Powered by ARSynth")
											.font(.footnote)
											.opacity(0.5)
									}.padding(24)
								}
							}
							.clipShape(SquircleShape(curvature: 9))
							.shadow(radius: 32, y: 16)
							.shadow(radius: 20)
						}
						.padding(6)
						.frame(width: geometry.size.width)
						.fixedSize()
					}
					.ignoresSafeArea()
					.transition(.move(edge: .bottom))
					.zIndex(3)
				} else if (showLoading) {
					VStack {
						Spacer()
						ZStack() {
							ZStack {
								VisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
									.transition(.opacity)
								
								VStack(spacing: 0) {
									VStack(alignment: .leading) {
										Text("Welcome")
											.font(.title3)
											.bold()
										Text("Please wait while the experience is being downloaded.")
											.font(.footnote)
										Spacer(minLength: 24)
										ProgressView(value: progress)
										Spacer(minLength: 12)
										
										Divider()
										
										Spacer(minLength: 12)
										
										Text("Powered by ARSynth")
											.font(.footnote)
											.opacity(0.5)
									}.padding(24)
								}
							}
							.clipShape(SquircleShape(curvature: 9))
							.shadow(radius: 32, y: 16)
							.shadow(radius: 20)
						}
						.padding(6)
						.frame(width: geometry.size.width)
						.fixedSize()
					}
					.ignoresSafeArea()
					.transition(.move(edge: .bottom))
					.zIndex(3)
//					.task {
//						loadScene(sceneID: sceneID!)
//					}
					
				} else if (showIntroduction) {
					IntroductionView(show: $showIntroduction, sceneDescription: $sceneDescription, posterImage: base64ToImage(base64: sceneDescription?.metadata.poster)).ignoresSafeArea().transition(.move(edge: .bottom))
						.zIndex(4)
				}
			}
			.environment(\.colorScheme, .dark)
			.ignoresSafeArea(.all)
			.onChange(of: sceneDescription) { value in
				withAnimation(.bouncy(duration: 0.5)) {
					if (value == nil) {
						showIntroduction = false
						showLoading = true
						blockScene = true
					} else {
						showIntroduction = true
						showLoading = false
					}
				}
			}
			.onChange(of: showIntroduction) { value in
				blockScene = value
			}
			.onChange(of: showID) { value in
				if (value == nil) {
					intervalTimer?.invalidate()
				} else {
					intervalTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { timer in
						Task {
							await loadShow(showIDstr: value!)
						}
					}
				}
			}
			.onChange(of: sceneID) { value in
				if (value != nil && (sceneDescription == nil || sceneDescription?.metadata.id != value)) {
					loadScene(sceneID: value!)
				}
			}
			.onAppear {
				if (sceneID != nil) {
					loadScene(sceneID: sceneID!)
				} else if (showID != nil) {
					intervalTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { timer in
						Task {
							await loadShow(showIDstr: showID!)
						}
					}
					
					Task {
						await loadShow(showIDstr: showID!)
					}
				}
			}
		}
	}
	
	 func loadShow(showIDstr: String) async {
		 do {
			let result: [ShowMetadata] = try await supabaseClient.database.from("shows").select().eq("id", value: showIDstr).execute().value
			
			if (result.count == 0) {
				showID = nil
			} else {
				if (result.first!.active_scene != sceneID) {
					sceneID = result.first!.active_scene
				}
//				
//				if (sceneDescription == nil || sceneDescription?.metadata.id != sceneID) {
//					loadScene(sceneID: sceneID!)
//				}
			}
		} catch {
			print(error)
		}
	}
	
	func loadScene(sceneID: String) {
		let headers = supabaseClient.storage.configuration.headers
		
		var url = supabaseClient.storage.configuration.url
		url.append(path: "/object/scenes/" + sceneID + ".json")
		
		let session = URLSession.shared
		var request = URLRequest(url: url)
		request.httpMethod = "GET"
		request.allHTTPHeaderFields = headers
		
		let downloadTask = session.downloadTask(with: request) { url, response, _  in
			do {
				let data = try? Data(contentsOf: url!)
				
				let inString = String(data: data!, encoding: .utf8)
				let outString = SceneDescriptionUpgrader.upgrade(data: inString!)
				
				let decoder = JSONDecoder()
				let scene = try decoder.decode(SceneDescription.self, from: outString!.data(using: .utf8)!)
				
				self.sceneDescription = scene
			} catch {
				print(error);
				
				fatalError()
			}
		}
		
		observation = downloadTask.progress.observe(\.fractionCompleted) { progress, _  in
			self.progress = progress.fractionCompleted
		}
		
		downloadTask.resume()
	}
}

#Preview {
	ContentView(sceneID: .constant(nil), showID: .constant(nil), supabaseClient: .constant(SupabaseClient(supabaseURL: URL(string: Config.SupabaseURL)!, supabaseKey: Config.SupabaseKey, options: SupabaseClientOptions())))
}
