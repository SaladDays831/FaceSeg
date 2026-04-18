import CoreGraphics

public struct FaceSegConfiguration: Sendable {
    public var drawDebugImage: Bool
    public var drawFacesImage: Bool
    public var drawCutoutFacesImage: Bool
    public var drawFacesInBoundingBoxes: Bool

    /// Side length (width == height) of each image in `facesInBoundingBoxes`.
    public var faceInBoundingBoxSize: CGFloat

    /// Drops face observations whose `faceCaptureQuality` is below this value.
    /// `nil` keeps every detected face. Vision's quality is a [0, 1] score; 0.3–0.5 is a reasonable floor.
    public var minimumFaceCaptureQuality: Float?

    public init(
        drawDebugImage: Bool = false,
        drawFacesImage: Bool = false,
        drawCutoutFacesImage: Bool = false,
        drawFacesInBoundingBoxes: Bool = false,
        faceInBoundingBoxSize: CGFloat = 512,
        minimumFaceCaptureQuality: Float? = nil
    ) {
        self.drawDebugImage = drawDebugImage
        self.drawFacesImage = drawFacesImage
        self.drawCutoutFacesImage = drawCutoutFacesImage
        self.drawFacesInBoundingBoxes = drawFacesInBoundingBoxes
        self.faceInBoundingBoxSize = faceInBoundingBoxSize
        self.minimumFaceCaptureQuality = minimumFaceCaptureQuality
    }
}
