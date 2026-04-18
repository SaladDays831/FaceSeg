import CoreGraphics

public struct FaceSegConfiguration: Sendable {
    public var drawDebugImage: Bool
    public var drawFacesImage: Bool
    public var drawCutoutFacesImage: Bool
    public var drawFacesInBoundingBoxes: Bool

    /// Side length (width == height) of each image in `facesInBoundingBoxes`.
    public var faceInBoundingBoxSize: CGFloat

    public init(
        drawDebugImage: Bool = false,
        drawFacesImage: Bool = false,
        drawCutoutFacesImage: Bool = false,
        drawFacesInBoundingBoxes: Bool = false,
        faceInBoundingBoxSize: CGFloat = 512
    ) {
        self.drawDebugImage = drawDebugImage
        self.drawFacesImage = drawFacesImage
        self.drawCutoutFacesImage = drawCutoutFacesImage
        self.drawFacesInBoundingBoxes = drawFacesInBoundingBoxes
        self.faceInBoundingBoxSize = faceInBoundingBoxSize
    }
}
