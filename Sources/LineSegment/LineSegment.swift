import CoreGraphics

/// A straight line segment between two points.
///
/// ```swift
/// let segment = LineSegment(
/// 	start: CGPoint(x: 0, y: 0),
/// 	end: CGPoint(x: 3, y: 4)
/// )
/// segment.length // 5
/// segment.midpoint // (1.5, 2)
/// ```
public struct LineSegment: Equatable, Sendable {
	
	// MARK: - Stored Properties
	
	/// The point where the segment starts.
	public let start: CGPoint
	/// The point where the segment ends.
	public let end: CGPoint
	
	// MARK: - Life Cycle
	
	/// Creates a line segment between two points.
	///
	/// - Parameters:
	///   - start: The point where the segment starts.
	///   - end: The point where the segment ends.
	public init(
		start: CGPoint,
		end: CGPoint
	) {
		self.start = start
		self.end = end
	}
	
}
