# FaceSeg

**FaceSeg** is a facial segmentation package written in Swift. It uses Apple's Vision framework and its facial observations + landmarks to create different images with segmented faces.

## Requirements
iOS 15.0+

## Installation
**Swift Package Manager:**
- File > Add Package Dependencies…
- Add `https://github.com/SaladDays831/FaceSeg.git`

## Usage

Create a `FaceSegConfiguration` with the outputs you want (everything defaults to `false` to save on performance — if nothing is enabled, only `metadata` is returned), pass it to `FaceSeg`, then `await` the result.

```swift
let config = FaceSegConfiguration(drawFacesImage: true, drawCutoutFacesImage: true)
let faceSeg = FaceSeg(configuration: config)

do {
    let result = try await faceSeg.segment(myCoolImage)
    print("Found \(result.metadata.faceCount) faces")
} catch {
    print("FaceSeg failed: \(error.localizedDescription)")
}
```

A working example can be found in the `FaceSegDemo` folder.

### `FaceSegConfiguration` parameters

**drawDebugImage** <br />
Original image with face bounding boxes, paths, and landmarks.
<p align="center">
<img src="Images/debugImage.JPG" alt="Debug image" title="Debug image" width="500"/>
</p>

**drawFacesImage** <br />
Image with the segmented faces on a transparent background. The location/scale of the faces is preserved.
<p align="center">
<img src="Images/facesImage.JPG" alt="Faces image" title="Faces image" width="500"/>
</p>

**drawCutoutFacesImage** <br />
Original image with transparent holes in place of the detected faces.
<p align="center">
<img src="Images/cutoutFacesImage.JPG" alt="Cutout Faces image" title="Cutout Faces image" width="500"/>
</p>

**faceInBoundingBoxSize** <br />
Side length (width == height) of the images in `facesInBoundingBoxes`. <br />
**drawFacesInBoundingBoxes** <br />
An array of detected faces as separate images.
<p align="middle">
  <img src="Images/faceInBoxImage1.JPG" width="200" />
  <img src="Images/faceInBoxImage2.JPG" width="200" />
</p>

### Note ⚠️
Running on the simulator doesn't work. This is an issue with Vision introduced with iOS 15.
https://developer.apple.com/forums/thread/690605

## License
FaceSeg is released under the MIT license. See LICENSE for details.
