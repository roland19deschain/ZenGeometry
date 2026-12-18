# ZenGeometry

[![Swift 6.4](https://img.shields.io/badge/Swift-6.4-orange.svg)](https://swift.org)
[![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20tvOS%20%7C%20macOS%20%7C%20watchOS-lightgrey.svg)](https://swift.org)
[![Swift Package Manager](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)](https://swift.org/package-manager/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

ZenGeometry is a lightweight 2D geometry library written in Swift. It works with Core Graphics types
(`CGPoint`, `CGVector`, `CGFloat`) and provides `LineSegment` — a line segment with measurements,
interpolation, intersection and corner rounding helpers.

## Requirements

- **iOS** 26.0+ / **tvOS** 26.0+ / **watchOS** 26.0+ / **macOS** 26.0+
- Xcode with Swift 6.4+
- Depends on [ZenCoreGraphics](https://github.com/roland19deschain/ZenCoreGraphics) (resolved automatically by SPM)

## Installation

ZenGeometry is distributed via [Swift Package Manager](https://swift.org/package-manager/):

```swift
dependencies: [
	.package(url: "https://github.com/roland19deschain/ZenGeometry.git", from: "3.0.0")
]
```

## Usage

```swift
import ZenGeometry

let segment = LineSegment(
	start: CGPoint(x: 0, y: 0),
	end: CGPoint(x: 3, y: 4)
)

segment.length          // 5
segment.midpoint        // (1.5, 2)
segment.vector          // (dx: 3, dy: 4)
segment.split(by: 0.25) // (0.75, 1) — the point at 25% of the way from start to end
segment.extended(by: 5) // LineSegment(start: (0, 0), end: (6, 8))
```

### Intersection

```swift
let diagonal = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 4, y: 4))
let antidiagonal = LineSegment(start: CGPoint(x: 0, y: 4), end: CGPoint(x: 4, y: 0))

diagonal.intersection(with: antidiagonal) // (2, 2)
```

`intersection(with:)` returns `nil` for segments that do not intersect, and for parallel or collinear segments.
Comparisons tolerate floating-point rounding errors, so segments whose end points almost coincide still intersect.

### Rounding corners

`inCircleCenter(to:cornerRadius:)` returns the center of a circle of the given radius that touches
two consecutive edges of a polygon, whatever the orientation of the polygon is. It is useful to build a path with rounded corners:

```swift
let top = LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0))
let right = LineSegment(start: CGPoint(x: 10, y: 0), end: CGPoint(x: 10, y: 10))

top.inCircleCenter(to: right, cornerRadius: 2)  // (8, 2)
top.inCircleCenter(to: right, cornerRadius: 11) // nil — the circle does not fit into the corner
```

A radius of `0` returns the corner itself; a negative radius or a radius too large for the segments returns `nil`.

### Angles

Angles are in radians. `angle(to:)` returns the signed rotation from one direction to another
in the `-π < angle ≤ π` range; a positive angle is a clockwise rotation in UIKit coordinates
(the y-axis pointing down).

## API overview

| Declaration | Description |
| --- | --- |
| `LineSegment(start:end:)` | A segment between two points; `Equatable`, `Sendable`. |
| `start`, `end` | The end points of the segment. |
| `length`, `midpoint`, `vector` | Basic measurements. |
| `angle(to:)` | The signed angle between the directions of two segments, in radians (`-π < angle ≤ π`). |
| `split(by:)` | The point at the given ratio between the start and end points. |
| `extended(by:)` | The segment with the end point moved along its direction. |
| `intersection(with:)` | The intersection point of two segments. |
| `inCircleCenter(to:cornerRadius:)` | The center of the circle inscribed in the corner of two segments. |

All public declarations are documented: use Quick Help in Xcode (⌥-click) for details and examples.

## License

ZenGeometry is released under an MIT license. See [LICENSE](LICENSE) for more information.
