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
            .strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(AppTheme.selected.preferredColorScheme == .dark ? 0.34 : 0.65),
                        AppTheme.border,
                        AppTheme.accent.opacity(0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.8
            )
            .accessibilityHidden(true)
    }
}

struct AppGlassBackground: View {
    var cornerRadius: CGFloat = AppTheme.contentCardCornerRadius
    var tint: Color = AppTheme.accent
    var focused = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            shape.fill(.ultraThinMaterial)
            shape.fill(AppTheme.cardBackground.opacity(0.58))
            shape.fill(tint.opacity(focused ? 0.13 : 0.045))
            shape.fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(focused ? 0.20 : 0.15),
                        Color.clear,
                        Color.white.opacity(0.035)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .compositingGroup()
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
            .background { AppGlassBackground(cornerRadius: cornerRadius) }
            .overlay { AppCardBorder(cornerRadius: cornerRadius) }
            .shadow(color: AppTheme.shadow, radius: 18, x: 0, y: 8)
    }
}

struct AppBannerPanel<Content: View>: View {
    var cornerRadius: CGFloat = 26
    let content: Content

    init(cornerRadius: CGFloat = 26, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(alignment: .bottom) {
                LinearGradient(
                    colors: [.clear, Color.black.opacity(0.44)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 60)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .allowsHitTesting(false)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.38), AppTheme.border, Color.white.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            }
            .compositingGroup()
            .shadow(color: Color.black.opacity(0.42), radius: 24, x: 0, y: 11)
    }
}

struct AppGlassTabItem: Identifiable {
    let id: Int
    let title: String
    let systemImage: String
}

struct AppGlassTabBar: View {
    let items: [AppGlassTabItem]
    @Binding var selection: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var activeColor: Color {
        AppTheme.selected.preferredColorScheme == .dark ? .white : AppTheme.accent
    }

    var body: some View {
        HStack(spacing: 3) {
            ForEach(items) { item in
                let isSelected = selection == item.id
                Button {
                    guard !isSelected else { return }
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(reduceMotion ? nil : .interactiveSpring(response: 0.32, dampingFraction: 0.84)) {
                        selection = item.id
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.systemImage)
                            .font(.system(size: 17, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                        Text(item.title)
                            .font(.system(size: 9, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                    }
                    .foregroundStyle(isSelected ? activeColor : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 17, style: .continuous)
                                .fill(AppTheme.accent.opacity(0.22))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.7)
                                }
                                .shadow(color: AppTheme.accent.opacity(0.24), radius: 9, y: 3)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(5)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppTheme.pageBackground.opacity(0.68))
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.17), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.36), AppTheme.border],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        }
        .shadow(color: Color.black.opacity(0.34), radius: 16, y: 7)
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
        .frame(maxWidth: 580)
        .frame(maxWidth: .infinity)
    }
}

struct AppPressableStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(
                reduceMotion ? nil : .spring(response: 0.26, dampingFraction: 0.82),
                value: configuration.isPressed
            )
    }
}

struct AppRowIcon: View {
    let systemName: String
    var tint: Color = AppTheme.accent
    var symbolSize: CGFloat = AppTheme.rowIconSize
    var frameSize: CGFloat = AppTheme.rowIconFrame

    var body: some View {
        let tile = RoundedRectangle(cornerRadius: 10, style: .continuous)
        ZStack {
            tile.fill(.ultraThinMaterial)
            tile.fill(tint.opacity(0.13))
            tile.fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.18), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            Image(systemName: systemName)
                .font(.system(size: symbolSize, weight: .semibold))
                .foregroundStyle(tint)
        }
        .overlay { tile.strokeBorder(tint.opacity(0.24), lineWidth: 0.7) }
        .shadow(color: tint.opacity(0.12), radius: 7, y: 2)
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
            .background {
                Circle().fill(.ultraThinMaterial)
                Circle().fill(AppTheme.cardBackground.opacity(0.58))
                Circle().fill(AppTheme.accent.opacity(0.05))
                Circle().fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.30), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            .overlay {
                Circle().strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), AppTheme.border],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
            }
            .shadow(color: AppTheme.accent.opacity(0.16), radius: 9, y: 3)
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
        .background { AppGlassBackground(cornerRadius: 16, tint: AppTheme.accent) }
        .overlay { AppCardBorder(cornerRadius: 16) }
        .shadow(color: AppTheme.shadow, radius: 10, y: 4)
        .padding(.horizontal, AppTheme.pageInset)
        .padding(.vertical, 9)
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
    static let resourceNames = ["bkebe", "dope1black", "dope2white", "evergarden2", "eyesbanner"]
    static let displayTitles = [
        "Banner animado",
        "WA Business - Black",
        "WA Business - White",
        "WA Business 8.0",
        "Eyes Banner"
    ]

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

struct AppBannerThumbnail: View {
    let resourceName: String
    var width: CGFloat = 92
    var height: CGFloat = 42

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.elevatedBackground)
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "film.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppTheme.accent.opacity(0.8))
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.white.opacity(0.20), lineWidth: 0.7)
        }
        .onAppear(perform: load)
        .accessibilityHidden(true)
    }

    private func load() {
        guard image == nil,
              let url = Bundle.main.url(forResource: resourceName, withExtension: "gif", subdirectory: "Banners") else {
            return
        }
        let maxPixelSize = Int(max(width, height) * 3)
        DispatchQueue.global(qos: .userInitiated).async {
            let thumbnail: UIImage?
            if let source = CGImageSourceCreateWithURL(url as CFURL, nil) {
                let options: [CFString: Any] = [
                    kCGImageSourceCreateThumbnailFromImageAlways: true,
                    kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
                    kCGImageSourceCreateThumbnailWithTransform: true
                ]
                thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
                    .map(UIImage.init(cgImage:))
            } else {
                thumbnail = nil
            }
            DispatchQueue.main.async {
                if let thumbnail { image = thumbnail }
            }
        }
    }
}

struct AppBannerPickerButton: View {
    @AppStorage(AppBannerSelection.storageKey)
    private var selectedIndex = AppBannerSelection.defaultIndex
    @Environment(\.appLanguage) private var language
    @State private var isPresented = false

    private var currentIndex: Int {
        AppBannerSelection.normalizedIndex(selectedIndex)
    }

    var body: some View {
        Button {
            isPresented = true
        } label: {
            AppToolbarIcon(systemName: "rectangle.stack.fill")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(language.text("home.banner.select_title"))
        .accessibilityValue(language.text("home.banner.number", Int32(currentIndex + 1)))
        .accessibilityHint(language.text("home.banner.select_hint"))
        .sheet(isPresented: $isPresented) {
            AppBannerPickerSheet(selectedIndex: $selectedIndex)
                .presentationDetents([.fraction(0.82), .large])
                .presentationDragIndicator(.visible)
        }
    }
}

private struct AppBannerPickerSheet: View {
    @Binding var selectedIndex: Int
    @Environment(\.appLanguage) private var language
    @Environment(\.dismiss) private var dismiss

    private var currentIndex: Int {
        AppBannerSelection.normalizedIndex(selectedIndex)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(language.text("home.banner.select_title"))
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(language.text("home.banner.select_hint"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                AppBannerPanel(cornerRadius: 22) {
                    AnimatedGIFView(
                        resourceName: AppBannerSelection.resourceName(for: currentIndex),
                        maximumPixelSize: 720
                    )
                    .frame(maxWidth: .infinity)
                    .aspectRatio(2.15, contentMode: .fit)
                    .clipped()
                }

                ScrollView(.vertical) {
                    VStack(spacing: 9) {
                        ForEach(Array(AppBannerSelection.resourceNames.enumerated()), id: \.offset) { index, resourceName in
                            let isSelected = currentIndex == index
                            Button {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                                    selectedIndex = index
                                }
                                dismiss()
                            } label: {
                                HStack(spacing: 11) {
                                    AppBannerThumbnail(resourceName: resourceName)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(language.text("home.banner.number", Int32(index + 1)))
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(.primary)
                                        Text(AppBannerSelection.displayTitles[index])
                                            .font(.system(size: 10, weight: .medium))
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                        Text("\(resourceName).gif")
                                            .font(.system(size: 9, design: .monospaced))
                                            .foregroundStyle(.tertiary)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if isSelected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundStyle(AppTheme.accent)
                                    } else {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 9)
                                .background {
                                    AppGlassBackground(cornerRadius: 16, focused: isSelected)
                                }
                                .overlay { AppCardBorder(cornerRadius: 16) }
                                .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(AppPressableStyle())
                            .accessibilityLabel("\(language.text("home.banner.number", Int32(index + 1))), \(AppBannerSelection.displayTitles[index])")
                            .accessibilityAddTraits(isSelected ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 2)
                }
                .frame(maxHeight: .infinity)
            }
            .padding(16)
            .background(AppTheme.groupedBackground.ignoresSafeArea())
            .navigationTitle(language.text("home.banner.select_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.text("common.close")) { dismiss() }
                }
            }
        }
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
