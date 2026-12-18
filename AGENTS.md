# AGENTS.md

Guidance for AI coding agents working in this repository.

## Project overview

ZenGeometry is a small library of 2D geometry primitives built on top of Core Graphics types.
Its main type is `LineSegment`: a segment between two `CGPoint`s with computations
(length, midpoint, angle, interpolation), extension, intersection and the center of a circle
inscribed in the corner of two segments (used to round polygon corners).

- Distribution: **Swift Package Manager only** (CocoaPods support was dropped — do not add a podspec).
- Swift tools version: **6.4**, language mode: **Swift 6** (strict concurrency checking is on).
- Platforms: iOS 26+, tvOS 26+, macOS 26+, watchOS 26+.
- Product: a single **static** library `ZenGeometry`.
- Dependency: [ZenCoreGraphics](https://github.com/roland19deschain/ZenCoreGraphics) (it brings
  [ZenSwift](https://github.com/roland19deschain/ZenSwift) transitively). Sibling library of the same author:
  [ZenUIKit](https://github.com/roland19deschain/ZenUIKit). Keep the major versions of the shared dependencies compatible.

## Layout

```
Package.swift                 SPM manifest (target path: Sources/, tests: Tests/)
Sources/
  LineSegment/
    LineSegment.swift                  the public LineSegment struct
    LineSegment+<Feature>.swift        public API: computations, extension, intersection, in-circle center
    LineSegment+Tolerance.swift        internal tolerance of floating-point comparisons
Tests/ZenGeometryTests.swift  XCTest target
```

Do not duplicate Core Graphics helpers here: extensions of `CGPoint`, `CGVector`, `CGSize`, `CGRect`
(and their operators) belong to ZenCoreGraphics. Use them from there, or add them there first.
Declaring members with the same names in both libraries makes these calls ambiguous in apps that import both.

## Build & test

```bash
swift build
swift test
# every platform must compile, not only macOS:
xcodebuild -scheme ZenGeometry -destination 'generic/platform=iOS' build
xcodebuild -scheme ZenGeometry -destination 'generic/platform=tvOS' build
xcodebuild -scheme ZenGeometry -destination 'generic/platform=watchOS' build
```

After code changes, build and run the tests to verify them; the build must stay free of warnings.

## Conventions

### Files and naming
- One feature per file, named `<Type>+<Feature>.swift`, placed in a folder named after the type
  (e.g. `Sources/LineSegment/LineSegment+Intersection.swift`).
- Files import only `CoreGraphics` (and `ZenCoreGraphics` when needed) — no UIKit/AppKit, the code must compile on every platform.

### Code style
- Indent with **tabs**.
- Blank lines keep the Xcode indentation: inside `{ ... }` a blank line consists of as many tabs as there are
  enclosing braces (one inside a type or an extension, two inside its method). Blank lines at the top level stay empty.
  Never strip this whitespace.
- Annotate the type of a local constant or variable when the compiler has to infer it from a non-trivial
  expression: arithmetic, `??`, ternary operators, collection literals, chains of closures, overloaded
  functions like `atan2` or `abs` (`let cross: CGFloat = a.dx * b.dy - a.dy * b.dx`). Do not annotate when
  the type is obvious: initializer calls, properties and methods with a known result type, casts and optional
  bindings of them (`let direction = vector`, `guard let corner = intersection(with: line)`).
- Avoid `static` stored properties and helper methods: keep constants and logic in instance properties and methods,
  or in a separate helper type whose instance does the work. Static convenience constructors such as
  `static var empty: Self` are fine.
- Public extensions are declared as `public extension Type { ... }` with a blank line
  after the opening brace and before the closing brace.
- Long calls are split one argument per line (see existing files).
- Group declarations with `// MARK: - <Section>` comments (`Stored Properties`, `Life Cycle`, protocol names).
- Prefer implicit returns for single-expression bodies.

### Geometry
- Angles are in radians; signed angles are normalized to the `-π < angle ≤ π` range.
- Orientation (clockwise / counterclockwise) is defined for a coordinate system with the y-axis
  pointing down (UIKit). Document the coordinate system whenever a result depends on it.
- Degenerate input (zero-length segments, parallel segments, zero or negative radius, `NaN`, infinity)
  must not produce `NaN`: return `nil` or a well-defined value and document it.
- Do not compare computed floating-point values exactly: use the relative `tolerance` of `LineSegment`
  (`Sources/LineSegment/LineSegment+Tolerance.swift`) so that rounding errors do not change the result.

### Public API
- The library is consumed by other projects: **do not rename, remove or change signatures/behaviour
  of public declarations** unless explicitly requested. Additive changes are fine.
- Everything meant for consumers must be `public`.
- Keep the code compatible with Swift 6 strict concurrency: no mutable global/static stored state,
  no `@unchecked Sendable` without a justification.
- Public value types are marked `Sendable` explicitly (it is not inferred for public types).

### Documentation
Every declaration has a `///` doc comment (no `/** */` blocks) in the following order:

````swift
/// One-sentence summary of what the declaration returns or does.
///
/// Optional discussion: edge cases, `nil` results, coordinate system, preconditions.
///
/// ```swift
/// LineSegment(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 10, y: 0)).split(by: 0.25) // (2.5, 0)
/// ```
///
/// - Parameter ratio: Description of the single parameter.
/// - Returns: Description of the result.
func split(by ratio: CGFloat) -> CGPoint
````

- Use `- Parameters:` with an indented list (`///   - name: ...`) when there is more than one parameter.
- Use `- Throws:` for throwing APIs, `- Precondition:` / `- Warning:` for crash conditions.
- Code examples use fenced ```` ```swift ```` blocks; the results in examples must be correct
  (cover them with tests in `Tests/ZenGeometryTests.swift`).
- Refer to code with backticks (`nil`, `true`, `CGPoint`), write "a Boolean value" for `Bool` results.
- Members that implement standard protocol requirements (`==`, `hash(into:)`, `description`,
  `init(from:)`, `encode(to:)`, literal initializers) inherit their documentation and need no comment.

## Repository rules
- Do not commit, push, tag or create branches unless the maintainer explicitly asks; leave changes in the working tree for review.
- `LICENSE` intentionally has no year in the copyright line.
