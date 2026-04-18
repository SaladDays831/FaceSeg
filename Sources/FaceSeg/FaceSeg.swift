import UIKit
import Vision

public struct FaceSeg: Sendable {

    public let configuration: FaceSegConfiguration

    public init(configuration: FaceSegConfiguration = .init()) {
        self.configuration = configuration
    }

    @concurrent
    public func segment(_ image: UIImage) async throws -> FaceSegResult {
        try Task.checkCancellation()
        let observations = try makeObservations(from: image)
        guard !observations.isEmpty else { return .noFaces() }

        try Task.checkCancellation()
        let faces = observations.compactMap { observation -> ProcessedFace? in
            guard let landmarks = landmarkPoints(for: observation, image: image) else { return nil }
            let box = GeometryUtil.convertBoundingBox(observation.boundingBox, imageSize: image.size)
            let path = buildCGPath(from: landmarks)
            return ProcessedFace(boundingBox: box, landmarks: landmarks, path: path)
        }

        let metadata = FaceSegMetadata(
            faceCount: faces.count,
            boundingBoxes: faces.map(\.boundingBox),
            landmarks: faces.map(\.landmarks),
            facePaths: faces.map(\.path)
        )

        try Task.checkCancellation()
        let debugImage = configuration.drawDebugImage ? drawDebugImage(faces: faces, image: image) : nil

        try Task.checkCancellation()
        let facesImage = configuration.drawFacesImage ? drawOnlyFaces(paths: faces.map(\.path), image: image) : nil

        try Task.checkCancellation()
        let cutoutImage = configuration.drawCutoutFacesImage ? drawImageWithoutFaces(paths: faces.map(\.path), image: image) : nil

        try Task.checkCancellation()
        let facesInBoxes = configuration.drawFacesInBoundingBoxes ? try drawFacesInBoundingBoxes(faces: faces, image: image) : nil

        return FaceSegResult(
            metadata: metadata,
            debugImage: debugImage,
            facesImage: facesImage,
            cutoutFacesImage: cutoutImage,
            facesInBoundingBoxes: facesInBoxes
        )
    }

    // MARK: - Vision

    private func makeObservations(from image: UIImage) throws -> [VNFaceObservation] {
        guard let cgImage = image.cgImage else {
            throw FaceSegError.imageConversionFailed
        }

        #if targetEnvironment(simulator)
        print("""
            FaceSeg: running on simulator. Vision face landmark detection is broken on the simulator \
            since iOS 15 — results will be incorrect. See https://developer.apple.com/forums/thread/690605
            """)
        #endif

        let orientation = GeometryUtil.cgImagePropertyOrientation(from: image.imageOrientation)
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])

        var observations: [VNFaceObservation] = []
        var callbackError: Error?
        let request = VNDetectFaceLandmarksRequest { request, error in
            if let error {
                callbackError = error
                return
            }
            observations = (request.results as? [VNFaceObservation]) ?? []
        }

        do {
            try handler.perform([request])
        } catch {
            throw FaceSegError.visionRequestFailed(description: error.localizedDescription)
        }

        if let callbackError {
            throw FaceSegError.visionRequestFailed(description: callbackError.localizedDescription)
        }
        return observations
    }

    // MARK: - Landmarks & paths

    private func landmarkPoints(for face: VNFaceObservation, image: UIImage) -> [CGPoint]? {
        guard let contour = face.landmarks?.faceContour,
              let firstContourPoint = contour.normalizedPoints.first,
              let lastContourPoint = contour.normalizedPoints.last,
              let leftEyebrow = face.landmarks?.leftEyebrow?.normalizedPoints.first,
              let rightEyebrow = face.landmarks?.rightEyebrow?.normalizedPoints.first
        else {
            return nil
        }

        var points: [CGPoint] = []
        for i in 0..<contour.pointCount {
            points.append(
                GeometryUtil.convertFacePoint(contour.normalizedPoints[i], faceBoundingBox: face.boundingBox, imageSize: image.size)
            )
        }

        let leftControlRaw = GeometryUtil.reflect(lastContourPoint, through: leftEyebrow)
        let rightControlRaw = GeometryUtil.reflect(firstContourPoint, through: rightEyebrow)

        let leftControl = GeometryUtil.convertFacePoint(leftControlRaw, faceBoundingBox: face.boundingBox, imageSize: image.size)
        let rightControl = GeometryUtil.convertFacePoint(rightControlRaw, faceBoundingBox: face.boundingBox, imageSize: image.size)
        let firstInImage = GeometryUtil.convertFacePoint(firstContourPoint, faceBoundingBox: face.boundingBox, imageSize: image.size)

        points.append(contentsOf: [leftControl, rightControl, firstInImage])
        return points
    }

    private func buildCGPath(from points: [CGPoint]) -> CGPath {
        let builder = SmoothBezierPathBuilder()
        builder.contractionFactor = 0.5
        return builder.buildPath(through: points).cgPath
    }

    // MARK: - Drawing

    private func makeRenderer(size: CGSize, scale: CGFloat) -> UIGraphicsImageRenderer {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: size, format: format)
    }

    private func drawDebugImage(faces: [ProcessedFace], image: UIImage) -> UIImage {
        let renderer = makeRenderer(size: image.size, scale: image.scale)

        return renderer.image { context in
            image.draw(in: CGRect(origin: .zero, size: image.size))

            var lineWidths: [CGFloat] = []

            for face in faces {
                context.cgContext.addRect(face.boundingBox)
                context.cgContext.setStrokeColor(UIColor.red.cgColor)
                let lineWidth = strokeLineWidth(for: face.boundingBox)
                lineWidths.append(lineWidth)
                context.cgContext.setLineWidth(lineWidth)
                context.cgContext.drawPath(using: .stroke)
            }

            context.cgContext.translateBy(x: 0, y: image.size.height)
            context.cgContext.scaleBy(x: 1.0, y: -1.0)

            for (i, face) in faces.enumerated() {
                context.cgContext.addPath(face.path)
                context.cgContext.setStrokeColor(UIColor.systemPink.cgColor)
                context.cgContext.setLineWidth(lineWidths[i])
                context.cgContext.drawPath(using: .stroke)
            }

            for (i, face) in faces.enumerated() {
                let radius = lineWidths[i]
                context.cgContext.setFillColor(UIColor.green.cgColor)
                for point in face.landmarks {
                    context.cgContext.addEllipse(in: CGRect(
                        x: point.x - radius, y: point.y - radius,
                        width: radius * 2, height: radius * 2
                    ))
                    context.cgContext.drawPath(using: .fill)
                }
            }
        }
    }

    private func drawOnlyFaces(paths: [CGPath], image: UIImage) -> UIImage {
        let renderer = makeRenderer(size: image.size, scale: image.scale)

        return renderer.image { context in
            image.draw(at: .zero)

            context.cgContext.translateBy(x: 0, y: image.size.height)
            context.cgContext.scaleBy(x: 1.0, y: -1.0)

            context.cgContext.setBlendMode(.clear)
            context.cgContext.setFillColor(UIColor.clear.cgColor)

            context.cgContext.addRect(CGRect(origin: .zero, size: image.size))
            for path in paths {
                context.cgContext.addPath(path)
            }
            context.cgContext.drawPath(using: .eoFill)
        }
    }

    private func drawImageWithoutFaces(paths: [CGPath], image: UIImage) -> UIImage {
        let renderer = makeRenderer(size: image.size, scale: image.scale)

        return renderer.image { context in
            image.draw(at: .zero)

            context.cgContext.translateBy(x: 0, y: image.size.height)
            context.cgContext.scaleBy(x: 1.0, y: -1.0)

            context.cgContext.setBlendMode(.clear)
            context.cgContext.setFillColor(UIColor.clear.cgColor)

            for path in paths {
                context.cgContext.addPath(path)
                context.cgContext.fillPath()
            }
        }
    }

    private func drawFacesInBoundingBoxes(faces: [ProcessedFace], image: UIImage) throws -> [UIImage] {
        let onlyFacesImage = drawOnlyFaces(paths: faces.map(\.path), image: image)
        guard let onlyFacesCG = onlyFacesImage.cgImage else {
            throw FaceSegError.renderingFailed
        }

        let targetSize = CGSize(
            width: configuration.faceInBoundingBoxSize,
            height: configuration.faceInBoundingBoxSize
        )

        return try faces.map { face in
            let pixelBox = CGRect(
                x: face.boundingBox.origin.x * image.scale,
                y: face.boundingBox.origin.y * image.scale,
                width: face.boundingBox.width * image.scale,
                height: face.boundingBox.height * image.scale
            )
            guard let cropped = onlyFacesCG.cropping(to: pixelBox) else {
                throw FaceSegError.renderingFailed
            }

            let renderer = makeRenderer(size: targetSize, scale: image.scale)
            return renderer.image { context in
                context.cgContext.translateBy(x: 0, y: targetSize.height)
                context.cgContext.scaleBy(x: 1.0, y: -1.0)
                context.cgContext.draw(cropped, in: CGRect(origin: .zero, size: targetSize))
            }
        }
    }

    private func strokeLineWidth(for box: CGRect) -> CGFloat {
        let refWidth: CGFloat = 530
        let refLineWidth: CGFloat = 10
        return box.height * refLineWidth / refWidth
    }
}

private struct ProcessedFace {
    let boundingBox: CGRect
    let landmarks: [CGPoint]
    let path: CGPath
}
