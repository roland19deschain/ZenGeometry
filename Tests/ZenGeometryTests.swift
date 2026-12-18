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
	
	func testIntersectionOfConsecutiveEdges() throws {
		let top: LineSegment = LineSegment(start: CGPoint(x: 0.1, y: 0.3), end: CGPoint(x: 10.7, y: 0.2))
		let right: LineSegment = LineSegment(start: CGPoint(x: 10.7, y: 0.2), end: CGPoint(x: 10.3, y: 9.9))
		let point: CGPoint = try XCTUnwrap(top.intersection(with: right))
		XCTAssertEqual(point.x, 10.7, accuracy: 1e-12)
		XCTAssertEqual(point.y, 0.2, accuracy: 1e-12)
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
