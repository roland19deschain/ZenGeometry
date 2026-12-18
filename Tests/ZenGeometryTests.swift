import XCTest
import CoreGraphics
@testable import ZenGeometry

final class ZenGeometryTests: XCTestCase {
	
	// MARK: - LineSegment
	
	func testLineSegmentStoresPoints() {
		let segment: LineSegment = LineSegment(
			start: CGPoint(x: 1, y: 2),
			end: CGPoint(x: 3, y: 4)
		)
		XCTAssertEqual(segment.start, CGPoint(x: 1, y: 2))
		XCTAssertEqual(segment.end, CGPoint(x: 3, y: 4))
		XCTAssertEqual(segment, LineSegment(start: CGPoint(x: 1, y: 2), end: CGPoint(x: 3, y: 4)))
		XCTAssertNotEqual(segment, LineSegment(start: CGPoint(x: 3, y: 4), end: CGPoint(x: 1, y: 2)))
	}
	
	func testMidpointAndLength() {
		let segment: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 3, y: 4))
		XCTAssertEqual(segment.length, 5)
		XCTAssertEqual(segment.midpoint, CGPoint(x: 1.5, y: 2))
		XCTAssertEqual(
			LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 2)).midpoint,
			CGPoint(x: 2, y: 1)
		)
	}
	
	func testVector() {
		XCTAssertEqual(
			LineSegment(start: CGPoint(x: 1, y: 2), end: CGPoint(x: 4, y: 6)).vector,
			CGVector(dx: 3, dy: 4)
		)
	}
	
	func testAngle() {
		let horizontal: LineSegment = LineSegment(start: .zero, end: CGPoint(x: 1, y: 0))
		let vertical: LineSegment = LineSegment(start: .zero, end: CGPoint(x: 0, y: 1))
		XCTAssertEqual(horizontal.angle(to: vertical), .pi / 2, accuracy: 1e-12)
		XCTAssertEqual(vertical.angle(to: horizontal), -.pi / 2, accuracy: 1e-12)
	}
	
	func testAngleIsNormalized() {
		// The direction angles are 3π/4 and -3π/4: the shortest rotation is π/2, not -3π/2.
		let first: LineSegment = LineSegment(start: .zero, end: CGPoint(x: -1, y: 1))
		let second: LineSegment = LineSegment(start: .zero, end: CGPoint(x: -1, y: -1))
		XCTAssertEqual(first.angle(to: second), .pi / 2, accuracy: 1e-12)
		XCTAssertEqual(second.angle(to: first), -.pi / 2, accuracy: 1e-12)
	}
	
	func testAngleOfOppositeDirectionsIsPi() {
		let right: LineSegment = LineSegment(start: .zero, end: CGPoint(x: 1, y: 0))
		let left: LineSegment = LineSegment(start: .zero, end: CGPoint(x: -1, y: 0))
		XCTAssertEqual(right.angle(to: left), .pi)
		XCTAssertEqual(left.angle(to: right), .pi)
	}
	
	func testAngleOfZeroLengthSegmentIsZero() {
		let point: LineSegment = LineSegment(start: CGPoint(x: 1, y: 1), end: CGPoint(x: 1, y: 1))
		let segment: LineSegment = LineSegment(start: .zero, end: CGPoint(x: -1, y: -1))
		XCTAssertEqual(point.angle(to: segment), 0)
		XCTAssertEqual(segment.angle(to: point), 0)
	}
	
	func testSplit() {
		let segment: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		XCTAssertEqual(segment.split(by: 0.25), CGPoint(x: 2.5, y: 0))
		XCTAssertEqual(segment.split(by: 0), segment.start)
		XCTAssertEqual(segment.split(by: 1), segment.end)
		XCTAssertEqual(segment.split(by: 1.5), CGPoint(x: 15, y: 0))
	}
	
	func testExtended() {
		let segment: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 3, y: 4))
		XCTAssertEqual(
			segment.extended(by: 5),
			LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 6, y: 8))
		)
		XCTAssertEqual(
			segment.extended(by: -2.5),
			LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 1.5, y: 2))
		)
	}
	
	func testExtendedZeroLengthSegmentIsUnchanged() {
		let point: LineSegment = LineSegment(start: CGPoint(x: 1, y: 1), end: CGPoint(x: 1, y: 1))
		XCTAssertEqual(point.extended(by: 10), point)
	}
	
	// MARK: - Intersection
	
	func testIntersection() {
		let diagonal: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 4))
		let antidiagonal: LineSegment = LineSegment(start: CGPoint(x: 0, y: 4), end: CGPoint(x: 4, y: 0))
		XCTAssertEqual(diagonal.intersection(with: antidiagonal), CGPoint(x: 2, y: 2))
		XCTAssertEqual(antidiagonal.intersection(with: diagonal), CGPoint(x: 2, y: 2))
	}
	
	func testIntersectionOfConsecutiveEdges() {
		let top: LineSegment = LineSegment(start: CGPoint(x: 0.1, y: 0.3), end: CGPoint(x: 10.7, y: 0.2))
		let right: LineSegment = LineSegment(start: CGPoint(x: 10.7, y: 0.2), end: CGPoint(x: 10.3, y: 9.9))
		XCTAssertEqual(top.intersection(with: right), top.end)
		XCTAssertEqual(right.intersection(with: top), right.start)
	}
	
	func testIntersectionOfAlmostTouchingSegments() {
		// The start point of the second segment differs from the end point of the first one by a rounding error.
		let top: LineSegment = LineSegment(start: CGPoint(x: 0.1, y: 0.3), end: CGPoint(x: 10.7, y: 0.2))
		let right: LineSegment = LineSegment(start: CGPoint(x: 10.7 + 1e-12, y: 0.2), end: CGPoint(x: 10.3, y: 9.9))
		XCTAssertEqual(top.intersection(with: right), top.end)
	}
	
	func testIntersectionOfAlmostCollinearSegmentsIsNil() {
		let bottom: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		let other: LineSegment = LineSegment(start: CGPoint(x: 5, y: 1e-12), end: CGPoint(x: 15, y: -1e-12))
		XCTAssertNil(bottom.intersection(with: other))
	}
	
	func testNoIntersection() {
		let bottom: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 0))
		// Parallel.
		XCTAssertNil(bottom.intersection(with: LineSegment(start: CGPoint(x: 0, y: 1), end: CGPoint(x: 4, y: 1))))
		// Collinear and overlapping.
		XCTAssertNil(bottom.intersection(with: LineSegment(start: CGPoint(x: 2, y: 0), end: CGPoint(x: 6, y: 0))))
		// The lines intersect outside of the segments.
		XCTAssertNil(bottom.intersection(with: LineSegment(start: CGPoint(x: 5, y: 1), end: CGPoint(x: 6, y: 2))))
		// Zero-length segment.
		XCTAssertNil(bottom.intersection(with: LineSegment(start: CGPoint(x: 2, y: 0), end: CGPoint(x: 2, y: 0))))
	}
	
	// MARK: - In-Circle Center
	
	func testInCircleCenterClockwise() {
		// The top edge, then the right edge (clockwise in UIKit coordinates).
		assertCenter(
			LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0)),
			LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10)),
			radius: 2,
			equals: CGPoint(x: 8, y: 2)
		)
		// The left edge going up, then the top edge.
		assertCenter(
			LineSegment(start: CGPoint(x: 10, y: 10), end: CGPoint(x: 10, y: 0)),
			LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 20, y: 0)),
			radius: 2,
			equals: CGPoint(x: 12, y: 2)
		)
	}
	
	func testInCircleCenterCounterClockwise() {
		// The bottom edge, then the right edge going up.
		assertCenter(
			LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0)),
			LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: -10)),
			radius: 2,
			equals: CGPoint(x: 8, y: -2)
		)
		// The right edge going up, then the top edge going left.
		assertCenter(
			LineSegment(start: CGPoint(x: 10, y: 10), end: CGPoint(x: 10, y: 0)),
			LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 0, y: 0)),
			radius: 2,
			equals: CGPoint(x: 8, y: 2)
		)
	}
	
	func testInCircleCenterOfObtuseCorner() {
		// A 120° corner: the center lies on the bisector at the distance of r / sin(60°) from the corner.
		let radius: CGFloat = 1
		let first: LineSegment = LineSegment(start: CGPoint(x: -10, y: 0), end: .zero)
		let second: LineSegment = LineSegment(start: .zero, end: CGPoint(x: 5, y: 5 * sqrt(3)))
		let distance: CGFloat = radius / sin(.pi / 3)
		assertCenter(
			first,
			second,
			radius: radius,
			equals: CGPoint(x: -distance * cos(.pi / 3), y: distance * sin(.pi / 3))
		)
	}
	
	func testInCircleCenterOfSmallCorner() {
		// The doubled area of the triangle is less than 1, the direction must still be clockwise.
		assertCenter(
			LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0.5, y: 0)),
			LineSegment(start: CGPoint(x: 0.5, y: 0), end: CGPoint(x: 0.5, y: 0.5)),
			radius: 0.1,
			equals: CGPoint(x: 0.4, y: 0.1)
		)
	}
	
	func testInCircleCenterOfZeroRadiusIsCorner() {
		let first: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		let second: LineSegment = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10))
		XCTAssertEqual(first.inCircleCenter(to: second, cornerRadius: 0), CGPoint(x: 10, y: 0))
	}
	
	func testInCircleCenterOfParallelSegmentsIsNil() {
		let first: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		let second: LineSegment = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 20, y: 0))
		XCTAssertNil(first.inCircleCenter(to: second, cornerRadius: 2))
	}
	
	func testInCircleCenterDocumentationExample() {
		let top: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		let right: LineSegment = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10))
		XCTAssertEqual(top.inCircleCenter(to: right, cornerRadius: 2), CGPoint(x: 8, y: 2))
		XCTAssertNil(top.inCircleCenter(to: right, cornerRadius: 11))
	}
	
	func testInCircleCenterOfNegativeRadiusIsNil() {
		let top: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		let right: LineSegment = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10))
		XCTAssertNil(top.inCircleCenter(to: right, cornerRadius: -2))
		XCTAssertNil(top.inCircleCenter(to: right, cornerRadius: .nan))
	}
	
	func testInCircleCenterOfTooLargeRadiusIsNil() {
		let top: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
		let shortRight: LineSegment = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 3))
		// The circle touches the sides at the distance of the radius from a right corner.
		assertCenter(top, shortRight, radius: 3, equals: CGPoint(x: 7, y: 3))
		XCTAssertNil(top.inCircleCenter(to: shortRight, cornerRadius: 3.1))
		XCTAssertNil(top.inCircleCenter(to: shortRight, cornerRadius: .infinity))
	}
	
	func testInCircleCenterOfCrossingSegments() {
		// The corner at (2, 2) is formed by the part of the diagonal towards (0, 0)
		// and the part of the antidiagonal towards (4, 0).
		let diagonal: LineSegment = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 4))
		let antidiagonal: LineSegment = LineSegment(start: CGPoint(x: 0, y: 4), end: CGPoint(x: 4, y: 0))
		assertCenter(diagonal, antidiagonal, radius: 1, equals: CGPoint(x: 2, y: 2 - sqrt(2)))
	}
	
	// MARK: - Helpers
	
	private func assertCenter(
		_ first: LineSegment,
		_ second: LineSegment,
		radius: CGFloat,
		equals expected: CGPoint,
		file: StaticString = #filePath,
		line: UInt = #line
	) {
		guard let center: CGPoint = first.inCircleCenter(
			to: second,
			cornerRadius: radius
		) else {
			XCTFail("The center is nil", file: file, line: line)
			return
		}
		XCTAssertEqual(center.x, expected.x, accuracy: 1e-9, file: file, line: line)
		XCTAssertEqual(center.y, expected.y, accuracy: 1e-9, file: file, line: line)
	}
	
}
