import CoreGraphics
import ZenCoreGraphics

public extension LineSegment {
	
	/// Returns the vector from the start point to the end point of the segment.
	///
	/// ```swift
	/// LineSegment(start: CGPoint(x: 1, y: 2), end: CGPoint(x: 4, y: 6)).vector // (dx: 3, dy: 4)
	/// ```
	var vector: CGVector {
		CGVector(
			from: start,
			to: end
		)
	}
	
}
