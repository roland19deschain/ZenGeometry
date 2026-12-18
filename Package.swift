// swift-tools-version: 6.4

import PackageDescription

let package = Package(
	name: "ZenGeometry",
	platforms: [
		.iOS(.v26),
		.tvOS(.v26),
		.macOS(.v26),
		.watchOS(.v26)
	],
	products: [
		.library(
			name: "ZenGeometry",
			type: .static,
			targets: ["ZenGeometry"]
		)
	],
	dependencies: [
		.package(url: "https://github.com/roland19deschain/ZenCoreGraphics.git", from: "3.0.0")
	],
	targets: [
		.target(
			name: "ZenGeometry",
			dependencies: [
				.product(name: "ZenCoreGraphics", package: "zencoregraphics")
			],
			path: "Sources/"
		),
		.testTarget(
			name: "ZenGeometryTests",
			dependencies: ["ZenGeometry"],
			path: "Tests/"
		)
	],
	swiftLanguageModes: [.v6]
)
