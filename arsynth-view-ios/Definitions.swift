import Foundation

@propertyWrapper
struct DefaultZero: Codable, Equatable {
	var wrappedValue: Float
	init(wrappedValue: Float = 0) { self.wrappedValue = wrappedValue }
	init(from decoder: Decoder) throws {
		let c = try decoder.singleValueContainer()
		wrappedValue = (try? c.decode(Float.self)) ?? 0
	}
	func encode(to encoder: Encoder) throws {
		var c = encoder.singleValueContainer()
		try c.encode(wrappedValue)
	}
}

enum TransformType: Int, Codable, Equatable {
	case TRANSLATE
	case ROTATE
	case SCALE
}

enum DriverType: Int, Codable, CaseIterable, Equatable {
	case SMOOTH
	case TRIANGLE
	case SAWTOOTH
	case SQUARE
	case NOISE
}

enum TextureType: Int, Codable, Equatable {
	case IMAGE
	case VIDEO
	case COLOR
	case ALPHA
}

enum TextureMode: Int, Codable, Equatable {
	case IMAGE
	case MASK
}

enum ActionType: Int, Codable, Equatable {
	case HYPERLINK
}

struct Venue: Decodable, Equatable {
	let title: String
	let size: OCTVector3
	@DefaultZero var orientation: Float
}

struct Color: Decodable, Equatable {
	@DefaultZero var r: Float
	@DefaultZero var g: Float
	@DefaultZero var b: Float
}

struct Opacity: Decodable, Equatable {
	@DefaultZero var value: Float
	let driver: Driver?
}

struct TextureAsset: Decodable, Equatable {
	let id: String
	let data: String
	let type: TextureType
}

struct Texture: Decodable, Equatable {
	let reference: String
	let mode: TextureMode
	let color: Color
	let opacity: Opacity?
}

struct SceneMetadata: Decodable, Identifiable, Equatable {
	let id: String
	let title: String
	let description: String
	let poster: String?
	let credit: String?
}

struct ShowMetadata: Decodable, Equatable {
	let id: String
	let title: String
	let user_id: String
	let active_scene: String
}

struct Driver: Decodable, Equatable {
	let type: DriverType
	@DefaultZero var duration: Float
	@DefaultZero var phase: Float
	let size: OCTVector3
}

struct Transform: Decodable, Equatable {
	let type: TransformType
	@DefaultZero var x: Float
	@DefaultZero var y: Float
	@DefaultZero var z: Float
	let driver: Driver?
}

struct Action: Decodable, Equatable {
	let type: ActionType
	let target: String
}

struct SceneObject: Decodable, Equatable {
	let id: String
	let transforms: [Transform]
	let texture: Texture
	let action: Action?
}

struct SceneDescription: Decodable, Equatable {
	let version: Int
	let metadata: SceneMetadata
	let objects: [SceneObject]
	let venue: Venue?
	let textures: [TextureAsset]
	@DefaultZero var environment_brightness: Float
}

extension SceneDescription {
	init(version: Int, metadata: SceneMetadata, objects: [SceneObject], venue: Venue?, textures: [TextureAsset], environment_brightness: Float = 0) {
		self.version = version
		self.metadata = metadata
		self.objects = objects
		self.venue = venue
		self.textures = textures
		self._environment_brightness = DefaultZero(wrappedValue: environment_brightness)
	}
}

struct OCTVector3: Decodable, Equatable {
	var x: Float
	var y: Float
	var z: Float

	init(x: Float = 0, y: Float = 0, z: Float = 0) {
		self.x = x; self.y = y; self.z = z
	}

	init(from decoder: Decoder) throws {
		let c = try decoder.container(keyedBy: CodingKeys.self)
		x = (try? c.decode(Float.self, forKey: .x)) ?? 0
		y = (try? c.decode(Float.self, forKey: .y)) ?? 0
		z = (try? c.decode(Float.self, forKey: .z)) ?? 0
	}

	private enum CodingKeys: String, CodingKey { case x, y, z }

	func length() -> Float {
		return sqrtf(x*x + y*y + z*z)
	}
}

struct OCTQuaternion {
	var x: Float = 0; var y: Float = 0; var z: Float = 0; var w: Float = 0;
	
	static func fromRotationMatrix(m: OCTMatrix) -> OCTQuaternion {
		var quaternion = OCTQuaternion()
		
		let trace = m.m11 + m.m22 + m.m33;
		
		if ( trace > 0 ) {
			let s = 0.5 / sqrtf( trace + 1.0 );
			
			quaternion.w = 0.25 / s
			quaternion.x = ( m.m32 - m.m23 ) * s
			quaternion.y = ( m.m13 - m.m31 ) * s
			quaternion.z = ( m.m21 - m.m12 ) * s
		} else if ( m.m11 > m.m22 && m.m11 > m.m33 ) {
			let s = 2.0 * sqrtf( 1.0 + m.m11 - m.m22 - m.m33 )
			
			quaternion.w = ( m.m32 - m.m23 ) / s
			quaternion.x = 0.25 * s
			quaternion.y = ( m.m12 + m.m21 ) / s
			quaternion.z = ( m.m13 + m.m31 ) / s
		} else if ( m.m22 > m.m33 ) {
			let s = 2.0 * sqrtf( 1.0 + m.m22 - m.m11 - m.m33 )
			
			quaternion.w = ( m.m13 - m.m31 ) / s
			quaternion.x = ( m.m12 + m.m21 ) / s
			quaternion.y = 0.25 * s
			quaternion.z = ( m.m23 + m.m32 ) / s
		} else {
			let s = 2.0 * sqrtf( 1.0 + m.m33 - m.m11 - m.m22 )
			
			quaternion.w = ( m.m21 - m.m12 ) / s
			quaternion.x = ( m.m13 + m.m31 ) / s
			quaternion.y = ( m.m23 + m.m32 ) / s
			quaternion.z = 0.25 * s
		}
		
		return quaternion
	}
}

struct OCTMatrix {
	var m11 : Float = 1, m21 : Float = 0, m31 : Float = 0, m41 : Float = 0
	var m12 : Float = 0, m22 : Float = 1, m32 : Float = 0, m42 : Float = 0
	var m13 : Float = 0, m23 : Float = 0, m33 : Float = 1, m43 : Float = 0
	var m14 : Float = 0, m24 : Float = 0, m34 : Float = 0, m44 : Float = 1
	
	subscript(index: Int) -> Float {
		assert({(index) -> Bool in return index >= 0 && index < 16 }(index), "Index out of range")
		
		switch(index) {
			case 0: return m11
			case 1: return m21
			case 2: return m31
			case 3: return m41
			case 4: return m12
			case 5: return m22
			case 6: return m32
			case 7: return m42
			case 8: return m13
			case 9: return m23
			case 10: return m33
			case 11: return m43
			case 12: return m14
			case 13: return m24
			case 14: return m34
			case 15: return m44
			default: fatalError()
		}
	}
	
	func determinant() -> Float {
		return (
			m41 * (
					m14 * m23 * m32
				  - m13 * m24 * m32
				  - m14 * m22 * m33
				  + m12 * m24 * m33
				  + m13 * m22 * m34
				  - m12 * m23 * m34
			) +
			m42 * (
					m11 * m23 * m34
				  - m11 * m24 * m33
				  + m14 * m21 * m33
				  - m13 * m21 * m34
				  + m13 * m24 * m31
				  - m14 * m23 * m31
			) +
			m43 * (
					m11 * m24 * m32
				  - m11 * m22 * m34
				  - m14 * m21 * m32
				  + m12 * m21 * m34
				  + m14 * m22 * m31
				  - m12 * m24 * m31
			) +
			m44 * (
				   -m13 * m22 * m31
				  - m11 * m23 * m32
				  + m11 * m22 * m33
				  + m13 * m21 * m32
				  - m12 * m21 * m33
				  + m12 * m23 * m31
			)
		);
	}
	
	static func makeTranslation(x: Float, y: Float, z: Float) -> OCTMatrix {
		var matrix = OCTMatrix();
		
		matrix.m11 = 1; matrix.m21 = 0; matrix.m31 = 0; matrix.m41 = 0;
		matrix.m12 = 0; matrix.m22 = 1; matrix.m32 = 0; matrix.m42 = 0;
		matrix.m13 = 0; matrix.m23 = 0; matrix.m33 = 1; matrix.m43 = 0;
		matrix.m14 = x; matrix.m24 = y; matrix.m34 = z; matrix.m44 = 1;
		
		return matrix;
	}
	
	static func makeIdentity() -> OCTMatrix {
		var matrix = OCTMatrix();
		
		matrix.m11 = 1; matrix.m21 = 0; matrix.m31 = 0; matrix.m41 = 0;
		matrix.m12 = 0; matrix.m22 = 1; matrix.m32 = 0; matrix.m42 = 0;
		matrix.m13 = 0; matrix.m23 = 0; matrix.m33 = 1; matrix.m43 = 0;
		matrix.m14 = 0; matrix.m24 = 0; matrix.m34 = 0; matrix.m44 = 1;
		
		return matrix;
	}
	
	static func makeScale(x: Float, y: Float, z: Float) -> OCTMatrix {
		var matrix = OCTMatrix();
		
		matrix.m11 = x; matrix.m21 = 0; matrix.m31 = 0; matrix.m41 = 0;
		matrix.m12 = 0; matrix.m22 = y; matrix.m32 = 0; matrix.m42 = 0;
		matrix.m13 = 0; matrix.m23 = 0; matrix.m33 = z; matrix.m43 = 0;
		matrix.m14 = 0; matrix.m24 = 0; matrix.m34 = 0; matrix.m44 = 1;
		
		return matrix;
	}
	
	static func makeEuler(x: Float, y: Float, z: Float) -> OCTMatrix {
		var matrix = OCTMatrix()
		
		let a = cosf( x ), b = sinf( x )
		let c = cosf( y ), d = sinf( y )
		let e = cosf( z ), f = sinf( z )
		
		let ae = a * e, af = a * f, be = b * e, bf = b * f
		
		matrix.m11 = c * e
		matrix.m12 = -c * f
		matrix.m13 = d
		
		matrix.m21 = af + be * d
		matrix.m22 = ae - bf * d
		matrix.m23 = -b * c
		
		matrix.m31 = bf - ae * d
		matrix.m32 = be + af * d
		matrix.m33 = a * c
		
		return matrix
	}
	
	static func multiply(a: OCTMatrix, b: OCTMatrix) -> OCTMatrix {
		var o = OCTMatrix()
		
		o.m11 = a.m11 * b.m11 + a.m12 * b.m21 + a.m13 * b.m31 + a.m14 * b.m41;
		o.m12 = a.m11 * b.m12 + a.m12 * b.m22 + a.m13 * b.m32 + a.m14 * b.m42;
		o.m13 = a.m11 * b.m13 + a.m12 * b.m23 + a.m13 * b.m33 + a.m14 * b.m43;
		o.m14 = a.m11 * b.m14 + a.m12 * b.m24 + a.m13 * b.m34 + a.m14 * b.m44;
		
		o.m21 = a.m21 * b.m11 + a.m22 * b.m21 + a.m23 * b.m31 + a.m24 * b.m41;
		o.m22 = a.m21 * b.m12 + a.m22 * b.m22 + a.m23 * b.m32 + a.m24 * b.m42;
		o.m23 = a.m21 * b.m13 + a.m22 * b.m23 + a.m23 * b.m33 + a.m24 * b.m43;
		o.m24 = a.m21 * b.m14 + a.m22 * b.m24 + a.m23 * b.m34 + a.m24 * b.m44;
		
		o.m31 = a.m31 * b.m11 + a.m32 * b.m21 + a.m33 * b.m31 + a.m34 * b.m41;
		o.m32 = a.m31 * b.m12 + a.m32 * b.m22 + a.m33 * b.m32 + a.m34 * b.m42;
		o.m33 = a.m31 * b.m13 + a.m32 * b.m23 + a.m33 * b.m33 + a.m34 * b.m43;
		o.m34 = a.m31 * b.m14 + a.m32 * b.m24 + a.m33 * b.m34 + a.m34 * b.m44;
		
		o.m41 = a.m41 * b.m11 + a.m42 * b.m21 + a.m43 * b.m31 + a.m44 * b.m41;
		o.m42 = a.m41 * b.m12 + a.m42 * b.m22 + a.m43 * b.m32 + a.m44 * b.m42;
		o.m43 = a.m41 * b.m13 + a.m42 * b.m23 + a.m43 * b.m33 + a.m44 * b.m43;
		o.m44 = a.m41 * b.m14 + a.m42 * b.m24 + a.m43 * b.m34 + a.m44 * b.m44;
		
		return o
	}
	
	func clone() -> OCTMatrix {
		var matrix = OCTMatrix();
		
		matrix.m11 = m11; matrix.m21 = m21; matrix.m31 = m31; matrix.m41 = m41;
		matrix.m12 = m12; matrix.m22 = m22; matrix.m32 = m32; matrix.m42 = m42;
		matrix.m13 = m13; matrix.m23 = m23; matrix.m33 = m33; matrix.m43 = m43;
		matrix.m14 = m14; matrix.m24 = m24; matrix.m34 = m34; matrix.m44 = m44;
		
		return matrix;
	}
	
	func decompose() -> (position: OCTVector3, rotation: OCTQuaternion, scale: OCTVector3) {
		var sx = OCTVector3(x: m11, y: m21, z: m31 ).length();
		let sy = OCTVector3(x: m12, y: m22, z: m32 ).length();
		let sz = OCTVector3(x: m13, y: m23, z: m33 ).length();
		
		let d = determinant()
		if ( d < 0 ) { sx = -sx; }
		
		var b = clone()
		
		let invSX = 1.0 / sx;
		let invSY = 1.0 / sy;
		let invSZ = 1.0 / sz;
		
		b.m11 *= invSX;
		b.m12 *= invSX;
		b.m13 *= invSX;
		
		b.m21 *= invSY;
		b.m22 *= invSY;
		b.m23 *= invSY;
		
		b.m31 *= invSZ;
		b.m32 *= invSZ;
		b.m33 *= invSZ;
		
		return (
			position: OCTVector3(x: m14, y: m24, z: m34),
			rotation: OCTQuaternion.fromRotationMatrix(m: b),
			scale: OCTVector3(x: sx, y: sy, z: sz)
		)
	}
}
