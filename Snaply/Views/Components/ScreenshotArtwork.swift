import SwiftUI

struct ScreenshotArtwork: View {
    let kind: ScreenshotArtworkKind

    var body: some View {
        ZStack {
            background
            content
                .padding(10)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private var background: some View {
        LinearGradient(
            colors: palette,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case .wifi:
            VStack(spacing: 8) {
                Image(systemName: "wifi")
                    .font(.system(size: 28, weight: .semibold))
                MiniLine(width: 0.8)
                MiniLine(width: 0.58)
                HStack { Text("WPA2").font(.caption2.bold()); Spacer() }
            }
            .foregroundStyle(Color(hex: 0x173C75))
        case .receipt:
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: "receipt").font(.title2)
                ForEach(0..<4, id: \.self) { index in
                    MiniLine(width: index == 3 ? 0.45 : 0.9)
                }
                Spacer()
                Text("$48.62").font(.caption.bold())
            }
            .foregroundStyle(Color(hex: 0x633015))
        case .reservation:
            VStack(spacing: 7) {
                Image(systemName: "fork.knife.circle.fill").font(.largeTitle)
                Text("RESERVATION").font(.caption2.bold())
                MiniLine(width: 0.85)
                Text("7:30 PM").font(.caption.bold())
            }
            .foregroundStyle(.white)
        case .calendar:
            VStack(spacing: 7) {
                Text("SAT").font(.caption2.bold())
                Text("24").font(.system(size: 34, weight: .bold, design: .rounded))
                MiniLine(width: 0.7)
            }
            .foregroundStyle(Color(hex: 0x704210))
        case .recipe:
            VStack(spacing: 8) {
                Image(systemName: "leaf.fill").font(.largeTitle)
                Text("LEMON PASTA").font(.caption2.bold())
                MiniLine(width: 0.75)
            }
            .foregroundStyle(Color(hex: 0x2B5E3E))
        case .product:
            VStack(spacing: 8) {
                Image(systemName: "lamp.desk.fill").font(.largeTitle)
                MiniLine(width: 0.75)
                Text("$39").font(.caption.bold())
            }
            .foregroundStyle(Color(hex: 0x49367C))
        case .weather:
            VStack(spacing: 8) {
                Image(systemName: "cloud.sun.fill").font(.largeTitle)
                Text("72°").font(.system(size: 30, weight: .bold, design: .rounded))
            }
            .foregroundStyle(Color(hex: 0x174C78))
        case .social:
            VStack(spacing: 8) {
                Image(systemName: "heart.fill").font(.largeTitle)
                MiniLine(width: 0.8)
                MiniLine(width: 0.55)
            }
            .foregroundStyle(Color(hex: 0x852F59))
        case .note:
            VStack(alignment: .leading, spacing: 7) {
                Image(systemName: "note.text").font(.title2)
                ForEach(0..<5, id: \.self) { index in
                    MiniLine(width: index.isMultiple(of: 2) ? 0.9 : 0.7)
                }
            }
            .foregroundStyle(Color(hex: 0x4C4F58))
        }
    }

    private var palette: [Color] {
        switch kind {
        case .wifi: [Color(hex: 0xE8F4FF), Color(hex: 0xC8DFFF)]
        case .receipt: [Color(hex: 0xFFF8EE), Color(hex: 0xF5D9BE)]
        case .reservation: [Color(hex: 0x735746), Color(hex: 0x251E1A)]
        case .calendar: [Color(hex: 0xFFF5D3), Color(hex: 0xF7DDA5)]
        case .recipe: [Color(hex: 0xD9F5DB), Color(hex: 0xB9DFC2)]
        case .product: [Color(hex: 0xEFE8FF), Color(hex: 0xD2C4F6)]
        case .weather: [Color(hex: 0xDDF4FF), Color(hex: 0xA9D5F0)]
        case .social: [Color(hex: 0xFFE8F2), Color(hex: 0xF4BFD6)]
        case .note: [Color(hex: 0xF9F4E7), Color(hex: 0xE5DFCF)]
        }
    }
}

private struct MiniLine: View {
    let width: CGFloat

    var body: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(.primary.opacity(0.18))
                .frame(width: proxy.size.width * width, height: 4)
        }
        .frame(height: 4)
    }
}
