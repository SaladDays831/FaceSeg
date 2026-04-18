import UIKit

public struct FaceSegResult: Sendable {
    public let metadata: FaceSegMetadata

    /// Original image with drawn paths, bounding boxes, and landmark dots.
    public let debugImage: UIImage?

    /// Segmented faces on a transparent background, positions preserved.
    public let facesImage: UIImage?

    /// Original image with transparent holes in place of detected faces.
    public let cutoutFacesImage: UIImage?

    /// Each detected face as a separate square image.
    public let facesInBoundingBoxes: [UIImage]?
}

extension FaceSegResult {
    static func noFaces() -> FaceSegResult {
        let metadata = FaceSegMetadata(faceCount: 0, boundingBoxes: [], landmarks: [], facePaths: [])
        return .init(
            metadata: metadata,
            debugImage: nil,
            facesImage: nil,
            cutoutFacesImage: nil,
            facesInBoundingBoxes: nil
        )
    }
}
