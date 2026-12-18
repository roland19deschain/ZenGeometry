import CoreGraphics
import ZenCoreGraphics

public extension LineSegment {
	
	/// Returns the center of the circle of the given radius inscribed in the corner
	/// formed by the receiver and the given segment.
	///
	/// The corner is formed at the intersection point of the segments by the part of the receiver
	/// before it (towards `start`) and the part of `line` after it (towards `line.end`).
	/// For two consecutive edges of a polygon, where the receiver ends where `line` starts,
	/// this is the corner of the polygon at their common vertex, whatever the orientation of the polygon is.
	/// The circle touches both sides of the corner, so its center can be used to round
	/// the corner with an arc of the given radius.
	///
	/// A radius of `0` returns the corner point itself. If the radius is too large,
	/// the circle would touch the lines that contain the segments outside of the segments,
	/// so the method returns `nil`.
	///
	/// ```swift
	/// let top = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
	/// let right = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10))
	/// top.inCircleCenter(to: right, cornerRadius: 2) // (8, 2)
	/// top.inCircleCenter(to: right, cornerRadius: 11) // nil
	/// ```
	///
	/// - Parameters:
	///   - line: The segment that forms the corner with the receiver.
	///   - cornerRadius: The radius of the inscribed circle.
	/// - Returns: The center of the inscribed circle, or `nil` if the segments do not intersect,
	///   are parallel or collinear, the radius is negative or the circle does not fit into the corner.
	func inCircleCenter(
		to line: LineSegment,
		cornerRadius: CGFloat
	) -> CGPoint? {
		guard
			cornerRadius >= 0,
			let corner: CGPoint = intersection(with: line)
		else {
			return nil
		}
		guard cornerRadius > 0 else {
			return corner
		}
		// The unit vectors from the corner along its sides.
		let side: CGVector = vector.reverse.normalized
		let lineSide: CGVector = line.vector.normalized
		// The sine and the cosine of the corner angle. The segments are not parallel, so the sine is not zero.
		let sine: CGFloat = abs(side.dx * lineSide.dy - side.dy * lineSide.dx)
		let cosine: CGFloat = side.dotProduct(lineSide)
		// The distance from the corner to the points where the circle touches the sides: r / tan(angle / 2).
		let tangentDistance: CGFloat = cornerRadius * (1 + cosine) / sine
		let sideLength: CGFloat = corner.distance(to: start)
		let lineSideLength: CGFloat = corner.distance(to: line.end)
		
		guard
			tangentDistance <= sideLength * (1 + Self.tolerance),
			tangentDistance <= lineSideLength * (1 + Self.tolerance)
		else {
			return nil
		}
		// The center lies on the bisector of the corner at the distance of r / sin(angle / 2),
		// the length of the sum of the unit vectors is 2 * cos(angle / 2).
		let bisector: CGVector = side + lineSide
		let scale: CGFloat = cornerRadius / sine
		
		return CGPoint(
			x: corner.x + bisector.dx * scale,
			y: corner.y + bisector.dy * scale
		)
	}
	
}
