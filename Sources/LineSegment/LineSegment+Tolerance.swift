import CoreGraphics

extension LineSegment {
	
	/// The relative tolerance of floating-point comparisons in geometric computations.
	///
	/// Values that differ by less than this fraction of the compared magnitudes are considered equal,
	/// so rounding errors do not change the result for points that should coincide.
	var tolerance: CGFloat {
		1e-9
	}
	
}
