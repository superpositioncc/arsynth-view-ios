import JavaScriptCore

class SceneDescriptionUpgrader {
	private static let context = JSContext()!
	private static var script: String? = nil;
	private static var upgrade: JSValue? = nil;
	private static var initialized = false;
	
	private static func initialize() {
		if (script == nil) {
			// Load lib/downloadScene.js
			guard let url = Bundle.main.url(forResource: "upgrade", withExtension: "js") else {
				print("Could not find upgrade.js")
				return
			}
			
			print("Successfully loaded upgrade.js")
			
			do {
				script = try String(contentsOf: url)
				
				SceneDescriptionUpgrader.context.evaluateScript(script)
				upgrade = SceneDescriptionUpgrader.context.objectForKeyedSubscript("upgrade")
				initialized = true;
				
				print("Successfully initialized upgrade.js")
			} catch {
				print("Error loading upgrade.js: \(error)")
				return
			}
		}
	}
	
	static func upgrade(data: String) -> String? {
		if (!initialized) { initialize() }
		
		print("Upgrading scene...")
		
		return upgrade?.call(withArguments: [data])?.toString()
		
//		let getVersion = SceneDownloader.context.objectForKeyedSubscript("getVersion")
		

//		let onFulfilled: @convention(block) (JSValue) -> Void = {
//			print($0)
//		}
//		let onRejected: @convention(block) (JSValue) -> Void = {
//			print($0)
//		}
//		let promiseArgs = [unsafeBitCast(onFulfilled, to: JSValue.self), unsafeBitCast(onRejected, to: JSValue.self)]
//		
//		// asynch() returns a promise. We need to wait for it to finish.
//		SceneDownloader.context.objectForKeyedSubscript("asynch")?.call(withArguments: [])?
//			.invokeMethod("then", withArguments: promiseArgs)
	}
}



