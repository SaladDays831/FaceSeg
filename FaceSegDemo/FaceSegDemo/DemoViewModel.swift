import SwiftUI
import FaceSeg

@MainActor
class DemoViewModel: ObservableObject {

    private let faceSeg = FaceSeg(configuration: FaceSegConfiguration(
        drawDebugImage: true,
        drawFacesImage: true,
        drawCutoutFacesImage: true,
        drawFacesInBoundingBoxes: true
    ))

    @Published var processedImages: [UIImage]?
    @Published var originalImage = UIImage(resource: .demoImg) {
        didSet {
            processedImages = nil
        }
    }

    @Published var showingImagePicker = false
    @Published var sourceType: UIImagePickerController.SourceType = .photoLibrary

    @Published var showingImagePreview = false
    @Published var selectedImageIndex = 0

    func processImage() {
        Task {
            do {
                let result = try await faceSeg.segment(originalImage)
                print("Finished processing image. Found \(result.metadata.faceCount) faces")

                var images = [result.debugImage, result.facesImage, result.cutoutFacesImage].compactMap { $0 }
                images.append(contentsOf: result.facesInBoundingBoxes ?? [])
                processedImages = images
            } catch {
                print("FaceSeg failed: \(error.localizedDescription)")
            }
        }
    }
}
