import CoreGraphics

public extension LineSegment {
	
	/// Returns a segment with the same start point and the end point moved
	/// along the direction of the segment by the given distance.
	///
	/// A negative distance shortens the segment. A zero-length segment has no direction,
	/// so it is returned unchanged.
	///
	/// ```swift
	/// LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 3, y: 4)).extended(by: 5)
	/// // LineSegment(start: (0, 0), end: (6, 8))
	/// ```
	///
	/// - Parameter distance: The distance to move the end point by.
	/// - Returns: The extended segment.
	func extended(
		by distance: CGFloat
	) -> LineSegment {
		let length: CGFloat = self.length
		guard length > 0 else {
			return self
		}
		let newEnd: CGPoint = CGPoint(
			x: end.x + (end.x - start.x) / length * distance,
			y: end.y + (end.y - start.y) / length * distance
		)
		return LineSegment(
			start: start,
			end: newEnd
		)
	}
	
}
