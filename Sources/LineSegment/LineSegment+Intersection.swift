import CoreGraphics
import ZenCoreGraphics

public extension LineSegment {
	
	/// Returns the point where the receiver and the given segment intersect.
	///
	/// The end points belong to the segments, so segments that only touch each other
	/// (for example, two consecutive edges of a polygon) intersect at the common point.
	/// The comparisons tolerate floating-point rounding errors: end points that almost coincide
	/// are considered touching, and the returned point always lies on the receiver.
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
	///   are parallel, collinear or have zero length.
	func intersection(
		with line: LineSegment
	) -> CGPoint? {
		let direction: CGVector = vector
		let lineDirection: CGVector = line.vector
		let offset: CGVector = CGVector(
			from: start,
			to: line.start
		)
		// The cross product of the directions: |direction| * |lineDirection| * sin(angle between them).
		let denominator: CGFloat = direction.dx * lineDirection.dy - direction.dy * lineDirection.dx
		let parallelThreshold: CGFloat = Self.tolerance * direction.length * lineDirection.length
		
		guard abs(denominator) > parallelThreshold else {
			return nil
		}
		// The positions of the intersection point on the segments: 0 is the start point, 1 is the end point.
		let ratio: CGFloat = (offset.dx * lineDirection.dy - offset.dy * lineDirection.dx) / denominator
		let lineRatio: CGFloat = (offset.dx * direction.dy - offset.dy * direction.dx) / denominator
		let range: ClosedRange<CGFloat> = -Self.tolerance...(1 + Self.tolerance)
		
		guard
			range.contains(ratio),
			range.contains(lineRatio)
		else {
			return nil
		}
		switch ratio {
		case ...0:
			return start
		case 1...:
			return end
		default:
			return split(by: ratio)
		}
	}
	
}
