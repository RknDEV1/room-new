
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
