import UIKit

/// Port of the `LxThroughPointsBezier` algorithm to Swift:
/// https://github.com/DeveloperLx/LxThroughPointsBezier-Swift
final class SmoothBezierPathBuilder {

    var contractionFactor: CGFloat = 0.7

    func buildPath(through points: [CGPoint]) -> UIBezierPath {
        let path = UIBezierPath()
        guard let first = points.first else { return path }
        let factor = max(0, contractionFactor)

        path.move(to: first)

        if points.count == 1 {
            return path
        }
        if points.count == 2 {
            path.addLine(to: points[1])
            return path
        }

        var previousPoint = CGPoint.zero
        var previousCenterPoint = CGPoint.zero
        var centerPoint = CGPoint.zero
        var centerPointDistance: CGFloat = 0
        var obliqueAngle: CGFloat = 0
        var previousControlPoint1 = CGPoint.zero
        var previousControlPoint2 = CGPoint.zero
        var controlPoint1 = CGPoint.zero

        for i in 0..<points.count {
            let pointI = points[i]

            if i > 0 {
                previousCenterPoint = centerPointOf(path.currentPoint, previousPoint)
                centerPoint = centerPointOf(previousPoint, pointI)
                centerPointDistance = distanceBetween(previousCenterPoint, centerPoint)
                obliqueAngle = obliqueAngleOfLineThrough(centerPoint, previousCenterPoint)

                let dx = 0.5 * factor * centerPointDistance * cos(obliqueAngle)
                let dy = 0.5 * factor * centerPointDistance * sin(obliqueAngle)
                previousControlPoint2 = CGPoint(x: previousPoint.x - dx, y: previousPoint.y - dy)
                controlPoint1 = CGPoint(x: previousPoint.x + dx, y: previousPoint.y + dy)
            }

            switch i {
            case 1:
                path.addQuadCurve(to: previousPoint, controlPoint: previousControlPoint2)
            case 2..<points.count - 1:
                path.addCurve(to: previousPoint, controlPoint1: previousControlPoint1, controlPoint2: previousControlPoint2)
            case points.count - 1:
                path.addCurve(to: previousPoint, controlPoint1: previousControlPoint1, controlPoint2: previousControlPoint2)
                path.addQuadCurve(to: pointI, controlPoint: controlPoint1)
            default:
                break
            }

            previousControlPoint1 = controlPoint1
            previousPoint = pointI
        }

        return path
    }

    private func obliqueAngleOfLineThrough(_ point1: CGPoint, _ point2: CGPoint) -> CGFloat {
        if point1.x > point2.x {
            return atan((point2.y - point1.y) / (point2.x - point1.x))
        } else if point1.x < point2.x {
            return .pi + atan((point2.y - point1.y) / (point2.x - point1.x))
        } else if point2.y - point1.y >= 0 {
            return .pi / 2
        } else {
            return -.pi / 2
        }
    }

    private func distanceBetween(_ point1: CGPoint, _ point2: CGPoint) -> CGFloat {
        hypot(point1.x - point2.x, point1.y - point2.y)
    }

    private func centerPointOf(_ point1: CGPoint, _ point2: CGPoint) -> CGPoint {
        CGPoint(x: (point1.x + point2.x) / 2, y: (point1.y + point2.y) / 2)
    }
}
