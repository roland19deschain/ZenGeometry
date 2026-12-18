import CoreGraphics
import ZenCoreGraphics

public extension LineSegment {
	
	/// Returns the center of the circle of the given radius inscribed in the corner
	/// formed by the receiver and the given segment.
	///
	/// The segments are expected to be two consecutive edges of a polygon: the receiver
	/// ends where `line` starts. The circle touches both segments, so its center can be
	/// used to round the corner with an arc of the given radius. If the radius is too large
	/// for the corner, the tangent points lie outside the segments, on the lines that contain them.
	/// A radius of `0` returns the corner point itself.
	///
	/// ```swift
	/// let top = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
	/// let right = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10))
	/// top.inCircleCenter(to: right, cornerRadius: 2) // ≈ (8, 2)
	/// ```
	///
	/// - Parameters:
	///   - line: The segment that forms the corner with the receiver, starting at its end point.
	///   - cornerRadius: The non-negative radius of the inscribed circle.
	/// - Returns: The center of the inscribed circle, or `nil` if the segments do not intersect,
	///   are parallel or collinear.
	func inCircleCenter(
		to line: LineSegment,
		cornerRadius: CGFloat
	) -> CGPoint? {
		guard let CA: CGPoint = intersection(with: line) else {
			return nil
		}
		// The distance from the corner to the points where the circle touches the segments.
		let a: CGFloat = cornerRadius * tan(vector.angle(to: line.vector) / 2)
		guard a != 0 else {
			return CA
		}
		let AB0: CGPoint = line.split(by: a / line.length)
		let AB1: CGPoint = split(by: 1 - a / length)
		var BC: CGPoint = CA
		let corner: [CGPoint] = [start, line.start, line.end]
		let cw: [CGPoint].CircularMotionDirection = corner.circularMotionDirection
		switch (AB1.x > AB0.x, AB1.y > AB0.y) {
		case (true, true), (false, false):
			if cw == .clockwise {
				BC = CGPoint(
					x: AB0.x + (CA.y - AB0.y) / a * cornerRadius,
					y: AB0.y - (CA.x - AB0.x) / a * cornerRadius
				)
			} else {
				BC = CGPoint(
					x: AB1.x + (CA.y - AB1.y) / a * cornerRadius,
					y: AB1.y - (CA.x - AB1.x) / a * cornerRadius
				)
			}
		case (true, false), (false, true):
			if cw == .clockwise {
				BC = CGPoint(
					x: AB0.x + (CA.y - AB0.y) / a * cornerRadius,
					y: AB0.y - (CA.x - AB0.x) / a * cornerRadius
				)
			} else {
				BC = CGPoint(
					x: AB0.x - (CA.y - AB0.y) / a * cornerRadius,
					y: AB0.y + (CA.x - AB0.x) / a * cornerRadius
				)
			}
		}
		return BC
	}
	
}
