import SwiftUI

// Liquid Glass helpers (macOS 26+) with graceful fallbacks for macOS 14/15.

extension View {
    /// `.glass` / `.glassProminent` button style on macOS 26+,
    /// `.bordered` / `.borderedProminent` on older systems.
    @ViewBuilder
    func adaptiveGlassButtonStyle(prominent: Bool = false) -> some View {
        if #available(macOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
            } else {
                self.buttonStyle(.glass)
            }
        } else {
            if prominent {
                self.buttonStyle(.borderedProminent)
            } else {
                self.buttonStyle(.bordered)
            }
        }
    }

    /// Fills the background with a shape concentric to its container on macOS 26+
    /// (follows the tighter window corners of macOS 27), or a fixed rounded
    /// rectangle on older systems.
    @ViewBuilder
    func adaptiveConcentricBackground<S: ShapeStyle>(_ style: S, minimumRadius: CGFloat) -> some View {
        if #available(macOS 26.0, *) {
            self.background(style, in: ConcentricRectangle(corners: .concentric(minimum: .fixed(minimumRadius)), isUniform: true))
        } else {
            self.background(style, in: RoundedRectangle(cornerRadius: minimumRadius, style: .continuous))
        }
    }

    /// Clips to a shape concentric to its container on macOS 26+,
    /// or a fixed rounded rectangle on older systems.
    @ViewBuilder
    func adaptiveConcentricClip(minimumRadius: CGFloat) -> some View {
        if #available(macOS 26.0, *) {
            self.clipShape(ConcentricRectangle(corners: .concentric(minimum: .fixed(minimumRadius)), isUniform: true))
        } else {
            self.clipShape(RoundedRectangle(cornerRadius: minimumRadius, style: .continuous))
        }
    }
}

/// Liquid Glass is only available from macOS 26.
var isLiquidGlassAvailable: Bool {
    if #available(macOS 26.0, *) { return true }
    return false
}
