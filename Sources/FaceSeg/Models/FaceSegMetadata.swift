import CoreGraphics

/// `facePaths` holds `CGPath` references, which are not Sendable in the standard library.
/// They are built once inside `FaceSeg.segment(_:)` and never mutated afterward, so the
/// struct is safe to pass across isolation boundaries — hence `@unchecked Sendable`.
public struct FaceSegMetadata: @unchecked Sendable {
    /// Number of successfully processed faces.
    public let faceCount: Int

    /// Pixel-space bounding box for each processed face.
    public let boundingBoxes: [CGRect]

    /// Landmark point coordinates (image space) for each processed face.
    public let landmarks: [[CGPoint]]

    /// Smoothed segmentation path for each processed face. Wrap in `UIBezierPath(cgPath:)` for UIKit drawing.
    public let facePaths: [CGPath]
}
