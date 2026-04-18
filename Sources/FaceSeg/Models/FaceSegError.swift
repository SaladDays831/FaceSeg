import Foundation

public enum FaceSegError: Error, LocalizedError, Sendable {
    case imageConversionFailed
    case visionRequestFailed(description: String)
    case renderingFailed

    public var errorDescription: String? {
        switch self {
        case .imageConversionFailed:
            return "Failed to convert the provided UIImage to CGImage."
        case .visionRequestFailed(let description):
            return "Vision request failed: \(description)"
        case .renderingFailed:
            return "Failed to render a segmented face image."
        }
    }
}
