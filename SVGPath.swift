import SwiftUI

/// Minimal parser for the absolute-command subset (M, L, C, Z) that Sketch
/// exports for "Combined Shape" paths — enough to turn your own logo
/// art into native SwiftUI `Path`s without shipping an SVG renderer (optional).
func svgPath(_ d: String) -> Path {
    var path = Path()
    let scanner = Scanner(string: d)
    scanner.charactersToBeSkipped = CharacterSet(charactersIn: " ,\n\t")
    let commandLetters = CharacterSet(charactersIn: "MLCZ")

    var command: Character = "M"
    var start = CGPoint.zero

    func number() -> CGFloat? {
        guard let value = scanner.scanDouble() else { return nil }
        return CGFloat(value)
    }

    while !scanner.isAtEnd {
        let beforeIndex = scanner.currentIndex
        if let ch = scanner.scanCharacter(), let scalar = ch.unicodeScalars.first, commandLetters.contains(scalar) {
            command = ch
        } else {
            scanner.currentIndex = beforeIndex
        }

        switch command {
        case "M":
            guard let x = number(), let y = number() else { return path }
            start = CGPoint(x: x, y: y)
            path.move(to: start)
            command = "L"
        case "L":
            guard let x = number(), let y = number() else { return path }
            path.addLine(to: CGPoint(x: x, y: y))
        case "C":
            guard let x1 = number(), let y1 = number(),
                  let x2 = number(), let y2 = number(),
                  let x = number(), let y = number() else { return path }
            path.addCurve(to: CGPoint(x: x, y: y),
                          control1: CGPoint(x: x1, y: y1),
                          control2: CGPoint(x: x2, y: y2))
        case "Z":
            path.closeSubpath()
        default:
            if number() == nil { return path }
        }
    }
    return path
}

/// Scales+centers a path drawn in its own SVG viewBox coordinate space to fit
/// (aspect-fit) an arbitrary destination rect.
func svgFitTransform(viewBox: CGSize, in rect: CGRect) -> CGAffineTransform {
    let scale = min(rect.width / viewBox.width, rect.height / viewBox.height)
    let scaledWidth = viewBox.width * scale
    let scaledHeight = viewBox.height * scale
    let dx = rect.minX + (rect.width - scaledWidth) / 2
    let dy = rect.minY + (rect.height - scaledHeight) / 2
    return CGAffineTransform(scaleX: scale, y: scale)
        .concatenating(CGAffineTransform(translationX: dx, y: dy))
}
