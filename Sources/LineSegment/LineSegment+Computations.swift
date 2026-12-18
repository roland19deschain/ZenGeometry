import CoreGraphics
import ZenCoreGraphics

public extension LineSegment {
	
	/// Returns the point halfway between the start and end points of the segment.
	///
	/// ```swift
	/// LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 2)).midpoint // (2, 1)
	/// ```
	var midpoint: CGPoint {
		CGPoint(
			x: (end.x + start.x) / 2,
			y: (end.y + start.y) / 2
		)
	}
	
	/// Returns the distance between the start and end points of the segment.
	///
	/// ```swift
	/// LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 3, y: 4)).length // 5
	/// ```
	var length: CGFloat {
		start.distance(to: end)
	}
	
	/// Returns the signed angle between the directions of the receiver and the given segment, in radians.
	///
	/// The result is the difference between the direction angles of the segments
	/// (each in the `-π...π` range), so it is not normalized and lies between `-2π` and `2π`.
	/// A positive value means a counterclockwise rotation in a coordinate system with
	/// the y-axis pointing up, which is a clockwise rotation in UIKit coordinates.
	///
	/// ```swift
	/// let horizontal = LineSegment(start: .zero, end: CGPoint(x: 1, y: 0))
	/// let vertical = LineSegment(start: .zero, end: CGPoint(x: 0, y: 1))
	/// horizontal.angle(to: vertical) // π / 2
	/// vertical.angle(to: horizontal) // -π / 2
	/// ```
	///
	/// - Parameter line: The segment to measure the angle to.
	/// - Returns: The angle by which the direction of the receiver must be rotated
	///   to match the direction of `line`.
	func angle(to line: LineSegment) -> CGFloat {
		let a: CGVector = vector
		let b: CGVector = line.vector
		return atan2(b.dy, b.dx) - atan2(a.dy, a.dx)
	}
	
	/// Returns the point that divides the segment in the given ratio.
	///
	/// A ratio of `0` returns the start point, a ratio of `1` returns the end point.
	/// Ratios outside the `0...1` range return points on the line that contains the segment,
	/// before the start point or after the end point.
	///
	/// ```swift
	/// LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0)).split(by: 0.25) // (2.5, 0)
	/// ```
	///
	/// - Parameter ratio: The ratio of the distance from the start point to the length of the segment.
	/// - Returns: The point at the given ratio between the start and end points.
	func split(by ratio: CGFloat) -> CGPoint {
		CGPoint(
			x: start.x + (end.x - start.x) * ratio,
			y: start.y + (end.y - start.y) * ratio
		)
	}
	
}
