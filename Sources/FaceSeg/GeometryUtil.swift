import CoreGraphics
import ImageIO
import UIKit

enum GeometryUtil {

    /// Reflection of `pointA` through `pointB` — a point on the line AB, as far from B as A is, on the far side of B.
    /// Returns `pointB` unchanged when the two points coincide.
    static func reflect(_ pointA: CGPoint, through pointB: CGPoint) -> CGPoint {
        let dx = pointA.x - pointB.x
        let dy = pointA.y - pointB.y
        guard dx != 0 || dy != 0 else { return pointB }
        return CGPoint(x: pointB.x - dx, y: pointB.y - dy)
    }

    /// Full mapping from `UIImage.Orientation` to the matching `CGImagePropertyOrientation`.
    static func cgImagePropertyOrientation(from imageOrientation: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .upMirrored: return .upMirrored
        case .down: return .down
        case .downMirrored: return .downMirrored
        case .left: return .left
        case .leftMirrored: return .leftMirrored
        case .right: return .right
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }

    /// Converts a Vision-normalized face bounding box (origin lower-left, 0...1) into pixel coordinates with origin top-left.
    static func convertBoundingBox(_ normalized: CGRect, imageSize: CGSize) -> CGRect {
        var box = normalized
        box.origin.x *= imageSize.width
        box.origin.y *= imageSize.height
        box.size.width *= imageSize.width
        box.size.height *= imageSize.height
        box.origin.y = imageSize.height - box.origin.y - box.height
        return box
    }

    /// Picks the face-normalized point furthest from the face's horizontal center (x = 0.5).
    /// Used to find the outer tip of an eyebrow region without depending on Vision's
    /// undocumented intra-region point ordering.
    static func outerTip(in points: [CGPoint]) -> CGPoint? {
        points.max(by: { abs($0.x - 0.5) < abs($1.x - 0.5) })
    }

    /// Converts a landmark point (normalized within a face's bounding box) into image pixel coordinates.
    static func convertFacePoint(_ point: CGPoint, faceBoundingBox: CGRect, imageSize: CGSize) -> CGPoint {
        let w = faceBoundingBox.size.width * imageSize.width
        let h = faceBoundingBox.size.height * imageSize.height
        let x = faceBoundingBox.origin.x * imageSize.width
        let y = faceBoundingBox.origin.y * imageSize.height
        return CGPoint(x: x + point.x * w, y: y + point.y * h)
    }
}
