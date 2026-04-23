import Foundation

var Drivers: Dictionary<DriverType, (_ driver: Driver, _ time: Double) -> OCTVector3> = [
	.SMOOTH: { (driver: Driver, time: Double) -> OCTVector3 in
		let t = time / Double(driver.duration) + Double(driver.phase)
		let value = sin(t * Double.pi * 2)
		
		return OCTVector3(
			x: Float(value * Double(driver.size.x)),
			y: Float(value * Double(driver.size.y)),
			z: Float(value * Double(driver.size.z))
		)
	},
	.TRIANGLE: { (driver: Driver, time: Double) -> OCTVector3 in
		let t = time / Double(driver.duration) + Double(driver.phase)
		let value = abs(t.truncatingRemainder(dividingBy: 1.0) * 2.0 - 1.0) * 2.0 - 1.0;
		
		return OCTVector3(
			x: Float(value * Double(driver.size.x)),
			y: Float(value * Double(driver.size.y)),
			z: Float(value * Double(driver.size.z))
		)
	},
	.SAWTOOTH: { (driver: Driver, time: Double) -> OCTVector3 in
		let t = time / Double(driver.duration) + Double(driver.phase)
		let value = t.truncatingRemainder(dividingBy: 1.0) * 2.0 - 1.0;
		
		return OCTVector3(
			x: Float(value * Double(driver.size.x)),
			y: Float(value * Double(driver.size.y)),
			z: Float(value * Double(driver.size.z))
		)
	},
	.SQUARE: { (driver: Driver, time: Double) -> OCTVector3 in
		let t = time / Double(driver.duration) + Double(driver.phase)
		let value = t.truncatingRemainder(dividingBy: 1.0) < 0.5 ? 1.0 : -1.0;
		
		return OCTVector3(
			x: Float(value * Double(driver.size.x)),
			y: Float(value * Double(driver.size.y)),
			z: Float(value * Double(driver.size.z))
		)
	},
	.NOISE: { (driver: Driver, time: Double) -> OCTVector3 in
		let t = time / Double(driver.duration) + Double(driver.phase)
		let value = [2, 3, 5, 7, 11].reduce(0.0) { (acc, prime) in
			let index = Double([2, 3, 5, 7, 11].firstIndex(of: prime)!)
			return acc + sin(prime * t + (index + 1) * Double.pi * sin(pow(0.5, index + 1) * t)) / prime
		}
		
		return OCTVector3(
			x: Float(value * Double(driver.size.x)),
			y: Float(value * Double(driver.size.y)),
			z: Float(value * Double(driver.size.z))
		)
	}
]
