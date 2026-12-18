import CoreGraphics

public extension LineSegment {
	
	/// Returns the point where the receiver and the given segment intersect.
	///
	/// The end points belong to the segments, so segments that only touch each other
	/// (for example, two consecutive edges of a polygon) intersect at the common point.
	/// Parallel and collinear segments have no single intersection point,
	/// so the method returns `nil` for them, even if they overlap.
	///
	/// ```swift
	/// let diagonal = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 4))
	/// let antidiagonal = LineSegment(start: CGPoint(x: 0, y: 4), end: CGPoint(x: 4, y: 0))
	/// diagonal.intersection(with: antidiagonal) // (2, 2)
	///
	/// let bottom = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 0))
	/// let top = LineSegment(start: CGPoint(x: 0, y: 1), end: CGPoint(x: 4, y: 1))
	/// bottom.intersection(with: top) // nil
	/// ```
	///
	/// - Parameter line: The segment to intersect the receiver with.
	/// - Returns: The intersection point, or `nil` if the segments do not intersect,
	///   are parallel or collinear.
	func intersection(
		with line: LineSegment
	) -> CGPoint? {
		let lhsDenominator: CGFloat = (line.end.y - line.start.y) * (end.x - start.x)
		let rhsDenominator: CGFloat = (line.end.x - line.start.x) * (end.y - start.y)
		var denominator: CGFloat = lhsDenominator - rhsDenominator
		
		let lhsUa: CGFloat = (line.end.x - line.start.x) * (start.y - line.start.y)
		let rhsUa: CGFloat = (line.end.y - line.start.y) * (start.x - line.start.x)
		var ua: CGFloat = lhsUa - rhsUa
		
		let lhsUb: CGFloat = (end.x - start.x) * (start.y - line.start.y)
		let rhsUb: CGFloat = (end.y - start.y) * (start.x - line.start.x)
		var ub: CGFloat = lhsUb - rhsUb
		
		if (denominator < 0) {
			ua = -ua
			ub = -ub
			denominator = -denominator
		}
		guard
			ua >= 0,
			ua <= denominator,
			ub >= 0,
			ub <= denominator,
			denominator != 0
		else {
			return nil
		}
		return CGPoint(
			x: start.x + ua / denominator * (end.x - start.x),
			y: start.y + ua / denominator * (end.y - start.y)
		)
	}
	
}
