import SwiftUI
import UIKit
import ImageIO

// MARK: - Persisted appearance

enum AppVisualTheme: String, CaseIterable, Identifiable {
    case black
    case gray
    case white
    case pink

    static let storageKey = "appearance.colorTheme"
    static let defaultTheme = AppVisualTheme.gray

    var id: String { rawValue }

    var title: String {
        switch self {
        case .black: return "Black"
        case .gray: return "Gray"
        case .white: return "White"
        case .pink: return "Pink"
        }
    }

    var preferredColorScheme: ColorScheme {
        self == .black || self == .gray ? .dark : .light
    }

    var accent: Color {
        switch self {
        case .black: return Color(red: 0.424, green: 0.608, blue: 1.00)
        case .gray: return Color(red: 0.424, green: 0.608, blue: 1.00)
        case .white: return Color(red: 0.30, green: 0.49, blue: 0.91)
        case .pink: return Color(red: 0.70, green: 0.27, blue: 0.42)
        }
    }

    var secondaryAccent: Color {
        switch self {
        case .black: return Color(red: 1.00, green: 0.478, blue: 0.00)
        case .gray: return Color(red: 1.00, green: 0.478, blue: 0.00)
        case .white: return Color(red: 0.91, green: 0.39, blue: 0.08)
        case .pink: return Color(red: 0.88, green: 0.54, blue: 0.64)
        }
    }

    var pageBackground: Color {
        switch self {
        case .black: return Color(red: 0.008, green: 0.020, blue: 0.051)
        case .gray: return Color(red: 0.027, green: 0.043, blue: 0.094)
        case .white: return Color(red: 0.95, green: 0.96, blue: 0.98)
        case .pink: return Color(red: 1.00, green: 0.94, blue: 0.96)
        }
    }

    var groupedBackground: Color {
        switch self {
        case .black: return Color(red: 0.025, green: 0.043, blue: 0.086)
        case .gray: return Color(red: 0.047, green: 0.067, blue: 0.125)
        case .white: return Color(red: 0.97, green: 0.976, blue: 0.99)
        case .pink: return Color(red: 1.00, green: 0.965, blue: 0.975)
        }
    }

    var cardBackground: Color {
        switch self {
        case .black: return Color(red: 0.055, green: 0.078, blue: 0.137)
        case .gray: return Color(red: 0.075, green: 0.098, blue: 0.165)
        case .white: return Color(red: 0.995, green: 0.997, blue: 1.00)
        case .pink: return Color(red: 1.00, green: 0.988, blue: 0.991)
        }
    }

    var elevatedBackground: Color {
        switch self {
        case .black: return Color(red: 0.090, green: 0.125, blue: 0.204)
        case .gray: return Color(red: 0.110, green: 0.145, blue: 0.235)
        case .white: return Color(red: 0.965, green: 0.975, blue: 0.995)
        case .pink: return .white
        }
    }

    var border: Color {
        switch self {
        case .black: return Color(red: 0.424, green: 0.608, blue: 1.00).opacity(0.15)
        case .gray: return Color(red: 0.424, green: 0.608, blue: 1.00).opacity(0.13)
        case .white: return Color.black.opacity(0.065)
        case .pink: return Color(red: 0.62, green: 0.26, blue: 0.39).opacity(0.12)
        }
    }

    var shadow: Color {
        switch self {
        case .black: return Color(red: 0.12, green: 0.30, blue: 0.72).opacity(0.12)
        case .gray: return Color(red: 0.12, green: 0.30, blue: 0.72).opacity(0.14)
        case .white: return .black.opacity(0.055)
        case .pink: return Color(red: 0.58, green: 0.25, blue: 0.38).opacity(0.09)
        }
    }

    static var selected: AppVisualTheme {
        AppVisualTheme(
            rawValue: UserDefaults.standard.string(forKey: storageKey) ?? defaultTheme.rawValue
        ) ?? defaultTheme
    }
}

// MARK: - Shared design tokens

enum AppTheme {
    static var selected: AppVisualTheme { AppVisualTheme.selected }
    static var accent: Color { selected.accent }
    static var secondaryAccent: Color { selected.secondaryAccent }
    static var pageBackground: Color { selected.pageBackground }
    static var groupedBackground: Color { selected.groupedBackground }
    static var cardBackground: Color { selected.cardBackground }
    static var elevatedBackground: Color { selected.elevatedBackground }
    static var consoleBackground: Color { selected.elevatedBackground }
    static var border: Color { selected.border }
    static var shadow: Color { selected.shadow }

    static let pageInset: CGFloat = 16
    static let minimumTapTarget: CGFloat = 44
    static let rowIconSize: CGFloat = 17
    static let rowIconFrame: CGFloat = 32
    static let fileRowIconSize: CGFloat = 17
    static let fileRowIconFrame: CGFloat = 34
    static let fileRowHeight: CGFloat = 62
    static let appIconSize: CGFloat = 36
    static let emptyIconSize: CGFloat = 30
    static let selectionIconSize: CGFloat = 18
    static let contentCardCornerRadius: CGFloat = 16
    static let contentCardInset: CGFloat = 16
    static let contentCardPadding: CGFloat = 16
}

struct AppCardBorder: View {
    var cornerRadius: CGFloat = AppTheme.contentCardCornerRadius

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(AppTheme.border, lineWidth: 0.8)
            .accessibilityHidden(true)
    }
}

struct AppCardSurface<Content: View>: View {
    var padding: CGFloat = AppTheme.contentCardPadding
    var cornerRadius: CGFloat = AppTheme.contentCardCornerRadius
    let content: Content

    init(
        padding: CGFloat = AppTheme.contentCardPadding,
        cornerRadius: CGFloat = AppTheme.contentCardCornerRadius,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(AppTheme.cardBackground)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent.opacity(0.075), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .overlay { AppCardBorder(cornerRadius: cornerRadius) }
            .shadow(color: AppTheme.shadow, radius: 18, x: 0, y: 7)
    }
}

struct AppPressableStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
            .opacity(configuration.isPressed ? 0.84 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct AppRowIcon: View {
    let systemName: String
    var tint: Color = AppTheme.accent
    var symbolSize: CGFloat = AppTheme.rowIconSize
    var frameSize: CGFloat = AppTheme.rowIconFrame

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(tint.opacity(0.13))
            Image(systemName: systemName)
                .font(.system(size: symbolSize, weight: .semibold))
                .foregroundStyle(tint)
        }
        .frame(width: frameSize, height: frameSize)
        .accessibilityHidden(true)
    }
}

struct AppToolbarIcon: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(AppTheme.accent)
            .frame(width: AppTheme.minimumTapTarget, height: AppTheme.minimumTapTarget)
            .background(AppTheme.cardBackground.opacity(0.9), in: Circle())
            .overlay { Circle().strokeBorder(AppTheme.border, lineWidth: 0.8) }
            .accessibilityHidden(true)
    }
}

struct AppSearchField: View {
    @Binding var text: String
    let prompt: String
    let clearLabel: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppTheme.accent.opacity(0.8))
                .accessibilityHidden(true)
            TextField(prompt, text: $text)
                .font(.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: AppTheme.minimumTapTarget)
        .background(
            AppTheme.cardBackground,
            in: RoundedRectangle(cornerRadius: 15, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(AppTheme.border, lineWidth: 0.8)
        }
        .padding(.horizontal, AppTheme.pageInset)
        .padding(.vertical, 9)
        .background(.bar)
    }
}

struct AppLogo: View {
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let icon = UIImage(named: "AppIcon60x60")
                ?? Bundle.main.path(forResource: "AppIcon60x60@2x", ofType: "png").flatMap(UIImage.init(contentsOfFile:))
                ?? UIImage(named: "AppIcon") {
                Image(uiImage: icon).resizable().scaledToFill()
            } else {
                Image(systemName: "slider.horizontal.3")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.accent)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
        .accessibilityHidden(true)
    }
}

enum AppBannerSelection {
    static let storageKey = "appearance.selectedBannerIndex"
    static let defaultIndex = 0
    static let resourceNames = (1...5).map { String(format: "banner_%02d", $0) }

    static func normalizedIndex(_ index: Int) -> Int {
        resourceNames.indices.contains(index) ? index : defaultIndex
    }

    static func resourceName(for index: Int) -> String {
        resourceNames[normalizedIndex(index)]
    }
}

struct AnimatedGIFView: UIViewRepresentable {
    let resourceName: String
    var maximumPixelSize: Int = 720
    var contentMode: UIView.ContentMode = .scaleAspectFill

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    final class Coordinator {
        var requestedKey: String?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = contentMode
        view.clipsToBounds = true
        view.backgroundColor = .clear
        view.accessibilityIgnoresInvertColors = true
        view.isAccessibilityElement = true
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        let key = "\(resourceName)-\(maximumPixelSize)-\(reduceMotion)"
        guard context.coordinator.requestedKey != key else { return }
        context.coordinator.requestedKey = key
        uiView.stopAnimating()
        uiView.animationImages = nil
        uiView.image = nil

        let coordinator = context.coordinator
        let shouldReduceMotion = reduceMotion
        DispatchQueue.global(qos: .userInitiated).async {
            let image = AnimatedGIFLoader.image(
                named: resourceName,
                maximumPixelSize: maximumPixelSize
            )
            DispatchQueue.main.async {
                guard coordinator.requestedKey == key else { return }
                guard let image else { return }
                if let frames = image.images, !frames.isEmpty {
                    if shouldReduceMotion {
                        uiView.image = frames.first
                    } else {
                        uiView.animationImages = frames
                        uiView.animationDuration = image.duration
                        uiView.animationRepeatCount = 0
                        uiView.startAnimating()
                    }
                } else {
                    uiView.image = image
                }
            }
        }
    }

    static func dismantleUIView(_ uiView: UIImageView, coordinator: Coordinator) {
        uiView.stopAnimating()
        uiView.animationImages = nil
    }
}

private enum AnimatedGIFLoader {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(named resourceName: String, maximumPixelSize: Int) -> UIImage? {
        let cacheKey = "\(resourceName)-\(maximumPixelSize)" as NSString
        if let cached = cache.object(forKey: cacheKey) { return cached }
        guard let url = Bundle.main.url(
            forResource: resourceName,
            withExtension: "gif",
            subdirectory: "Banners"
        ), let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }

        let frameCount = CGImageSourceGetCount(source)
        guard frameCount > 0 else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: maximumPixelSize,
            kCGImageSourceCreateThumbnailWithTransform: true
        ]
        var frames: [UIImage] = []
        var totalDuration: TimeInterval = 0

        for index in 0..<frameCount {
            guard let cgFrame = CGImageSourceCreateThumbnailAtIndex(
                source,
                index,
                options as CFDictionary
            ) else { continue }
            frames.append(UIImage(cgImage: cgFrame))

            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as NSDictionary?
            let gifProperties = properties?[kCGImagePropertyGIFDictionary] as? NSDictionary
            let unclamped = (gifProperties?[kCGImagePropertyGIFUnclampedDelayTime] as? NSNumber)?.doubleValue
            let clamped = (gifProperties?[kCGImagePropertyGIFDelayTime] as? NSNumber)?.doubleValue
            totalDuration += max(unclamped ?? clamped ?? 0.08, 0.035)
        }

        guard let animated = UIImage.animatedImage(
            with: frames,
            duration: max(totalDuration, 0.1)
        ) else { return nil }
        cache.setObject(animated, forKey: cacheKey)
        return animated
    }
}

struct AppBannerCycleButton: View {
    @AppStorage(AppBannerSelection.storageKey)
    private var selectedIndex = AppBannerSelection.defaultIndex

    private var currentIndex: Int {
        AppBannerSelection.normalizedIndex(selectedIndex)
    }

    private var nextIndex: Int {
        (currentIndex + 1) % AppBannerSelection.resourceNames.count
    }

    var body: some View {
        Button {
            let newIndex = nextIndex
            selectedIndex = newIndex
            UISelectionFeedbackGenerator().selectionChanged()
            UIAccessibility.post(
                notification: .announcement,
                argument: String(format: "Banner %02d of %02d", newIndex + 1, AppBannerSelection.resourceNames.count)
            )
        } label: {
            AppToolbarIcon(systemName: "rectangle.stack.fill")
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Change banner")
        .accessibilityValue(String(format: "Banner %02d of %02d", currentIndex + 1, AppBannerSelection.resourceNames.count))
        .accessibilityHint("Cycles through the five animated banners")
    }
}


struct AppThemeCycleButton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(AppVisualTheme.storageKey)
    private var themeRawValue = AppVisualTheme.defaultTheme.rawValue

    private var currentTheme: AppVisualTheme {
        AppVisualTheme(rawValue: themeRawValue) ?? .defaultTheme
    }

    private var nextTheme: AppVisualTheme {
        switch currentTheme {
        case .black: return .gray
        case .gray: return .white
        case .white: return .pink
        case .pink: return .black
        }
    }

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.18)) {
                themeRawValue = nextTheme.rawValue
            }
        } label: {
            AppToolbarIcon(systemName: "paintpalette.fill")
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Change theme")
        .accessibilityValue(currentTheme.title)
        .accessibilityHint("Cycles through Black, Gray, White and Pink")
    }
}
