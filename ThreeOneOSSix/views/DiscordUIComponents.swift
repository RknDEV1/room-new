
import SwiftUI
import UIKit

// MARK: - Discord visual components for Room

enum DiscordMTHaptics {
    static func select() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    static func tap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}

struct DiscordCutCornerShape: Shape {
    var cut: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let c = min(cut, min(rect.width, rect.height) / 3)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + c, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - c))
        path.addLine(to: CGPoint(x: rect.maxX - c, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + c))
        path.closeSubpath()
        return path
    }
}

struct DiscordGlassBackground: View {
    var radius: CGFloat = 18
    var cut: CGFloat = 0
    var tint: Color? = nil
    var focused = false
    var fill: Double = 0.14
    var stroke: Double = 0.20

    var body: some View {
        let shape = RoundedRectangle(
            cornerRadius: radius,
            style: .continuous
        )

        ZStack {
            shape.fill(.ultraThinMaterial)
            shape.fill(Color(red: 0.047, green: 0.047, blue: 0.063).opacity(0.35))

            if let tint {
                shape.fill(tint.opacity(focused ? 0.15 : 0.06))
            }

            shape.fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(fill),
                        Color.clear,
                        Color.white.opacity(fill * 0.35)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            shape.fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(focused ? 0.16 : 0.10),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .center
                )
            )

            shape.stroke(
                Color.white.opacity(focused ? stroke + 0.26 : stroke),
                lineWidth: 0.7
            )

            if focused, let tint {
                shape.stroke(tint.opacity(0.55), lineWidth: 1.1)
            }
        }
        .compositingGroup()
        .shadow(
            color: Color.black.opacity(focused ? 0.34 : 0.22),
            radius: focused ? 18 : 14,
            y: focused ? 8 : 6
        )
        .clipShape(
            cut > 0
                ? AnyShape(DiscordCutCornerShape(cut: cut))
                : AnyShape(shape)
        )
    }
}

struct DiscordGlassButtonStyle: ButtonStyle {
    var radius: CGFloat = 16
    var tint: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                DiscordGlassBackground(
                    radius: radius,
                    tint: tint ?? .white,
                    focused: configuration.isPressed,
                    fill: configuration.isPressed ? 0.22 : 0.12
                )
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(
                .spring(response: 0.26, dampingFraction: 0.82),
                value: configuration.isPressed
            )
    }
}

struct DiscordGlassPanel<Content: View>: View {
    var radius: CGFloat = 26
    let content: Content

    init(
        radius: CGFloat = 26,
        @ViewBuilder content: () -> Content
    ) {
        self.radius = radius
        self.content = content()
    }

    var body: some View {
        content
            .clipShape(
                RoundedRectangle(
                    cornerRadius: radius,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: radius,
                    style: .continuous
                )
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.38),
                            Color.white.opacity(0.05),
                            Color.white.opacity(0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
            }
            .compositingGroup()
            .shadow(
                color: Color.black.opacity(0.42),
                radius: 26,
                y: 12
            )
    }
}


// MARK: - Discord liquid segmented control

struct DiscordLiquidSegmented<Value: Hashable>: View {
    let values: [Value]
    let title: (Value) -> String
    @Binding var selection: Value

    var accent: Color = AppTheme.accent
    var enabled: (Value) -> Bool = { _ in true }

    private var selectedIndex: Int {
        values.firstIndex(of: selection) ?? 0
    }

    var body: some View {
        GeometryReader { geo in
            let count = max(1, values.count)
            let width = geo.size.width / CGFloat(count)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.black.opacity(0.22))

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.7)

                ZStack {
                    DiscordCutCornerShape(cut: 9)
                        .fill(.ultraThinMaterial)

                    DiscordCutCornerShape(cut: 9)
                        .fill(accent.opacity(0.20))

                    DiscordCutCornerShape(cut: 9)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.18),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )

                    DiscordCutCornerShape(cut: 9)
                        .stroke(Color.white.opacity(0.22), lineWidth: 0.7)
                }
                .frame(width: max(0, width - 6), height: 32)
                .offset(x: CGFloat(selectedIndex) * width + 3)
                .animation(
                    .interactiveSpring(
                        response: 0.34,
                        dampingFraction: 0.82
                    ),
                    value: selection
                )
                .shadow(color: accent.opacity(0.25), radius: 8, y: 2)

                HStack(spacing: 0) {
                    ForEach(Array(values.enumerated()), id: \.offset) { _, value in
                        Button {
                            choose(value)
                        } label: {
                            Text(title(value))
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.2)
                                .foregroundStyle(
                                    value == selection ? Color.primary : Color.secondary
                                )
                                .opacity(enabled(value) ? 1 : 0.35)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(!enabled(value))
                    }
                }
            }
            .frame(height: 38)
            .contentShape(Rectangle())
            .simultaneousGesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { gesture in
                        guard width > 0 else { return }

                        let index = Int(
                            (gesture.location.x / width).rounded(.down)
                        )

                        guard values.indices.contains(index) else { return }

                        let candidate = values[index]
                        guard enabled(candidate), candidate != selection else {
                            return
                        }

                        DiscordMTHaptics.select()
                        selection = candidate
                    }
            )
        }
        .frame(height: 38)
    }

    private func choose(_ value: Value) {
        guard enabled(value) else {
            DiscordMTHaptics.warning()
            return
        }

        guard value != selection else { return }

        DiscordMTHaptics.select()

        withAnimation(
            .interactiveSpring(response: 0.34, dampingFraction: 0.82)
        ) {
            selection = value
        }
    }
}

// MARK: - Discord glass switch

struct DiscordGlassSwitch: View {
    @Binding var isOn: Bool

    var tint: Color = AppTheme.accent

    @Environment(\.isEnabled) private var isEnabled
    @State private var animating = false

    var body: some View {
        Button {
            guard isEnabled, !animating else { return }

            animating = true
            DiscordMTHaptics.select()

            withAnimation(.spring(response: 0.30, dampingFraction: 0.72)) {
                isOn.toggle()
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.34) {
                animating = false
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? tint : Color.white.opacity(0.10))

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.22),
                                Color.clear,
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                Capsule()
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.7)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color.white.opacity(0.74)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay {
                        Circle()
                            .strokeBorder(
                                Color.white.opacity(0.65),
                                lineWidth: 0.5
                            )
                    }
                    .overlay(alignment: .topLeading) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 6, height: 6)
                            .blur(radius: 0.6)
                            .offset(x: 4, y: 3)
                    }
                    .frame(width: 20, height: 20)
                    .padding(3)
                    .shadow(
                        color: Color.black.opacity(0.28),
                        radius: 2,
                        y: 1
                    )
            }
            .frame(width: 46, height: 28)
            .opacity(isEnabled ? 1 : 0.42)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ativar função")
        .accessibilityValue(isOn ? "Ligado" : "Desligado")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
