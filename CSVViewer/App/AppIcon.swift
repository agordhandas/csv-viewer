import AppKit

/// Generates the app icon programmatically
enum AppIcon {
    /// Create and set the application icon
    @MainActor
    static func setAppIcon() {
        let icon = NSImage(size: NSSize(width: 256, height: 256))

        // Add multiple representations for different sizes
        for size in [16, 32, 64, 128, 256, 512] {
            if let rep = createIconRepresentation(size: CGFloat(size)) {
                icon.addRepresentation(rep)
            }
        }

        NSApplication.shared.applicationIconImage = icon
    }

    /// Create a bitmap representation at the specified size
    private static func createIconRepresentation(size: CGFloat) -> NSBitmapImageRep? {
        let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(size),
            pixelsHigh: Int(size),
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        )

        guard let rep = rep else { return nil }

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

        drawIcon(size: size)

        NSGraphicsContext.restoreGraphicsState()

        return rep
    }

    /// Draw the icon at the specified size
    private static func drawIcon(size: CGFloat) {
        let bounds = NSRect(x: 0, y: 0, width: size, height: size)

        // Dark charcoal background
        let bgColor = NSColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1.0)

        // Rounded rectangle background (macOS style)
        let cornerRadius = size * 0.22
        let bgPath = NSBezierPath(roundedRect: bounds.insetBy(dx: size * 0.02, dy: size * 0.02), xRadius: cornerRadius, yRadius: cornerRadius)
        bgColor.setFill()
        bgPath.fill()

        // "CSV" text - centered, white, bold
        let fontSize = size * 0.32
        let font = NSFont.systemFont(ofSize: fontSize, weight: .semibold)

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.white,
            .paragraphStyle: paragraphStyle
        ]

        let text = "CSV"
        let textSize = text.size(withAttributes: textAttributes)
        let textRect = NSRect(
            x: (size - textSize.width) / 2,
            y: (size - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        text.draw(in: textRect, withAttributes: textAttributes)
    }
}
