import SwiftUI

// MARK: - Tab bar (rounded SF Symbols, Airbnb-adjacent)

enum SnapMindGlyph {
    static let tabHome = "house.circle.fill"
    static let tabImport = "plus.circle.fill"
    static let tabLibrary = "square.grid.2x2.fill"
    static let tabReview = "rectangle.stack.fill"
    static let tabSettings = "gearshape.circle.fill"
}

struct SnapMindIcon: View {
    let systemName: String
    var size: CGFloat = 20
    var weight: Font.Weight = .semibold

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size, weight: weight, design: .rounded))
            .symbolRenderingMode(.monochrome)
    }
}

// MARK: - Clay / “3D service” tiles (Airbnb Services–like: soft blob + gloss + shadow)

/// Category icon: bundled 3D art sits directly on the card surface—no tile, shadow, or mat—so it reads as a normal illustration on the UI (`Other` keeps the clay blob + SF Symbol).
struct ClayCategoryIcon: View {
    let category: ScreenshotCategory
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let assetName = category.categoryAssetImageName {
                Image(assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            } else {
                clayBlobWithSymbol
            }
        }
        .frame(width: size, height: size)
    }

    private var clayBlobWithSymbol: some View {
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.14))
                .frame(width: size * 0.72, height: size * 0.2)
                .offset(y: size * 0.44)
                .blur(radius: 5)

            RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [gradientPair.0, gradientPair.1],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(0.14), radius: 10, y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.55), .white.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )

            Image(systemName: category.roundedIconName)
                .font(.system(size: size * 0.36, weight: .semibold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.92)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .black.opacity(0.18), radius: 1, y: 1)
        }
        .frame(width: size, height: size * 1.05)
    }

    private var gradientPair: (Color, Color) {
        switch category {
        case .learn:
            return (
                Color(red: 0.62, green: 0.78, blue: 0.98),
                Color(red: 0.32, green: 0.52, blue: 0.92)
            )
        case .inspire:
            return (
                Color(red: 0.98, green: 0.72, blue: 0.86),
                Color(red: 0.86, green: 0.42, blue: 0.68)
            )
        case .todo:
            return (
                Color(red: 0.68, green: 0.94, blue: 0.82),
                Color(red: 0.22, green: 0.74, blue: 0.58)
            )
        case .other:
            return (
                Color(red: 0.9, green: 0.91, blue: 0.94),
                Color(red: 0.62, green: 0.66, blue: 0.74)
            )
        }
    }
}

/// Generic clay tile for Review / Ideas rows (single accent gradient).
struct ClayAccentIcon: View {
    let systemName: String
    let top: Color
    let bottom: Color
    var size: CGFloat = 48

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.12))
                .frame(width: size * 0.7, height: size * 0.18)
                .offset(y: size * 0.4)
                .blur(radius: 4)

            RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                .fill(LinearGradient(colors: [top, bottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(0.12), radius: 8, y: 5)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .topLeading,
                                endPoint: .center
                            ),
                            lineWidth: 1.5
                        )
                )

            Image(systemName: systemName)
                .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.15), radius: 1, y: 1)
        }
        .frame(width: size, height: size * 1.02)
    }
}

// MARK: - Colors & type

enum SnapMindStyle {
    static let royalBlue = Color(red: 0.16, green: 0.35, blue: 0.92)
    static let royalBlueDeep = Color(red: 0.12, green: 0.25, blue: 0.72)
    static let background = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let cardSurface = Color.white
    static let textPrimary = Color(red: 0.14, green: 0.14, blue: 0.17)

    static func serif(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}
