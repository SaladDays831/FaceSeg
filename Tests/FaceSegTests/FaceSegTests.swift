import Testing
import UIKit
import ImageIO
@testable import FaceSeg

@Suite("GeometryUtil")
struct GeometryUtilTests {

    @Test("reflect returns the mirror of pointA through pointB")
    func reflectBasic() {
        let a = CGPoint(x: 0, y: 0)
        let b = CGPoint(x: 3, y: 4)
        let result = GeometryUtil.reflect(a, through: b)
        #expect(result == CGPoint(x: 6, y: 8))
    }

    @Test("reflect returns pointB when pointA == pointB (no divide by zero)")
    func reflectCoincident() {
        let p = CGPoint(x: 10, y: 20)
        #expect(GeometryUtil.reflect(p, through: p) == p)
    }

    @Test("orientation mapping covers all UIImage.Orientation cases", arguments: [
        (UIImage.Orientation.up, CGImagePropertyOrientation.up),
        (.upMirrored, .upMirrored),
        (.down, .down),
        (.downMirrored, .downMirrored),
        (.left, .left),
        (.leftMirrored, .leftMirrored),
        (.right, .right),
        (.rightMirrored, .rightMirrored)
    ])
    func orientationMap(pair: (UIImage.Orientation, CGImagePropertyOrientation)) {
        #expect(GeometryUtil.cgImagePropertyOrientation(from: pair.0) == pair.1)
    }

    @Test("convertBoundingBox flips Y and scales to pixel space")
    func convertBoundingBox() {
        // Normalized box: lower-left origin, 0..1.
        let normalized = CGRect(x: 0.25, y: 0.5, width: 0.5, height: 0.25)
        let imageSize = CGSize(width: 100, height: 100)
        let result = GeometryUtil.convertBoundingBox(normalized, imageSize: imageSize)
        // x: 0.25 * 100 = 25. width/height: 50 and 25.
        // y flip: 100 - (0.5 * 100) - 25 = 100 - 50 - 25 = 25.
        #expect(result == CGRect(x: 25, y: 25, width: 50, height: 25))
    }

    @Test("convertFacePoint maps a face-local point into image space")
    func convertFacePoint() {
        let face = CGRect(x: 0.1, y: 0.2, width: 0.4, height: 0.4)
        let imageSize = CGSize(width: 100, height: 100)
        // face-local (0.5, 0.5) -> image (0.1*100 + 0.5*0.4*100, 0.2*100 + 0.5*0.4*100) = (30, 40)
        let result = GeometryUtil.convertFacePoint(CGPoint(x: 0.5, y: 0.5), faceBoundingBox: face, imageSize: imageSize)
        #expect(result == CGPoint(x: 30, y: 40))
    }

    @Test("outerTip picks the point furthest from x = 0.5")
    func outerTipPicksFurthestFromCenter() {
        // Simulated eyebrow region on the left side of the face: outer tip has x ≈ 0.1.
        let leftBrow = [
            CGPoint(x: 0.30, y: 0.65),
            CGPoint(x: 0.22, y: 0.67),
            CGPoint(x: 0.10, y: 0.70)
        ]
        #expect(GeometryUtil.outerTip(in: leftBrow) == CGPoint(x: 0.10, y: 0.70))

        // Simulated right-side eyebrow: outer tip has x ≈ 0.9.
        let rightBrow = [
            CGPoint(x: 0.70, y: 0.65),
            CGPoint(x: 0.78, y: 0.67),
            CGPoint(x: 0.90, y: 0.70)
        ]
        #expect(GeometryUtil.outerTip(in: rightBrow) == CGPoint(x: 0.90, y: 0.70))
    }

    @Test("outerTip returns nil for empty input")
    func outerTipEmpty() {
        #expect(GeometryUtil.outerTip(in: []) == nil)
    }
}

@Suite("SmoothBezierPathBuilder")
struct SmoothBezierPathBuilderTests {

    @Test("empty input returns an empty path without crashing")
    func zeroPoints() {
        let path = SmoothBezierPathBuilder().buildPath(through: [])
        #expect(path.isEmpty)
    }

    @Test("single point yields a path with just a move")
    func onePoint() {
        let p = CGPoint(x: 10, y: 20)
        let path = SmoothBezierPathBuilder().buildPath(through: [p])
        #expect(!path.isEmpty)
        #expect(path.currentPoint == p)
    }

    @Test("two points yields a line")
    func twoPoints() {
        let a = CGPoint(x: 0, y: 0)
        let b = CGPoint(x: 100, y: 100)
        let path = SmoothBezierPathBuilder().buildPath(through: [a, b])
        #expect(!path.isEmpty)
        #expect(path.currentPoint == b)
    }

    @Test("three or more points produces a curve through them")
    func manyPoints() {
        let points = [
            CGPoint(x: 0, y: 0),
            CGPoint(x: 50, y: 20),
            CGPoint(x: 100, y: 0),
            CGPoint(x: 50, y: -20)
        ]
        let path = SmoothBezierPathBuilder().buildPath(through: points)
        #expect(!path.isEmpty)
        #expect(!path.bounds.isEmpty)
    }

    @Test("negative contractionFactor is clamped instead of crashing")
    func negativeContractionFactor() {
        let builder = SmoothBezierPathBuilder()
        builder.contractionFactor = -1
        let path = builder.buildPath(through: [
            CGPoint(x: 0, y: 0),
            CGPoint(x: 10, y: 10),
            CGPoint(x: 20, y: 0)
        ])
        #expect(!path.isEmpty)
    }
}

@Suite("FaceSegConfiguration")
struct FaceSegConfigurationTests {

    @Test("defaults are all-off with 512 bounding-box size and no quality floor")
    func defaults() {
        let config = FaceSegConfiguration()
        #expect(config.drawDebugImage == false)
        #expect(config.drawFacesImage == false)
        #expect(config.drawCutoutFacesImage == false)
        #expect(config.drawFacesInBoundingBoxes == false)
        #expect(config.faceInBoundingBoxSize == 512)
        #expect(config.minimumFaceCaptureQuality == nil)
    }

    @Test("memberwise init overrides only the specified fields")
    func memberwiseInit() {
        let config = FaceSegConfiguration(
            drawFacesImage: true,
            faceInBoundingBoxSize: 256,
            minimumFaceCaptureQuality: 0.4
        )
        #expect(config.drawFacesImage == true)
        #expect(config.faceInBoundingBoxSize == 256)
        #expect(config.minimumFaceCaptureQuality == 0.4)
        #expect(config.drawDebugImage == false)
        #expect(config.drawCutoutFacesImage == false)
        #expect(config.drawFacesInBoundingBoxes == false)
    }
}
