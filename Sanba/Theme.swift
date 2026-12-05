import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
    static let cream100 = Color(hex: 0xFFFBF7)
    static let cream200 = Color(hex: 0xFFF3E8)
    static let cream300 = Color(hex: 0xFFE5D0)
    static let tangerine400 = Color(hex: 0xFF945E)
    static let tangerine500 = Color(hex: 0xFF7A3D)
    static let tangerine600 = Color(hex: 0xF2611F)
    static let cocoa700 = Color(hex: 0x5C4338)
    static let cocoa900 = Color(hex: 0x2A1D18)
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.cream300, lineWidth: 1))
    }
}

extension View {
    func card() -> some View { modifier(CardStyle()) }
}

/// The Sanba tangerine mascot, drawn with SwiftUI shapes.
struct MascotView: View {
    var size: CGFloat = 120
    @State private var floating = false

    var body: some View {
        let s = size / 120
        ZStack {
            // Leaf
            Ellipse().fill(Color(hex: 0x7AC77A)).frame(width: 22 * s, height: 10 * s)
                .rotationEffect(.degrees(20)).offset(x: -8 * s, y: -44 * s)
            Ellipse().fill(Color(hex: 0x5CB35C)).frame(width: 22 * s, height: 10 * s)
                .rotationEffect(.degrees(-20)).offset(x: 8 * s, y: -45 * s)
            // Body
            RoundedRectangle(cornerRadius: 36 * s, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0xFFA570), Color.tangerine500],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 80 * s, height: 74 * s)
                .offset(y: 3 * s)
            Ellipse().fill(Color.white.opacity(0.35)).frame(width: 28 * s, height: 14 * s)
                .rotationEffect(.degrees(-18)).offset(x: -15 * s, y: -20 * s)
            // Eyes
            ForEach([-16.0, 16.0], id: \.self) { x in
                Circle().fill(Color.cocoa900).frame(width: 9.6 * s, height: 9.6 * s)
                    .offset(x: x * s, y: 3 * s)
            }
            // Cheeks
            ForEach([-26.0, 26.0], id: \.self) { x in
                Ellipse().fill(Color(hex: 0xFF5A36).opacity(0.38)).frame(width: 12 * s, height: 7 * s)
                    .offset(x: x * s, y: 11 * s)
            }
            // Smile
            Text("ω").font(.system(size: 14 * s, weight: .bold)).foregroundColor(.cocoa900)
                .offset(y: 10 * s)
        }
        .frame(width: size, height: size)
        .offset(y: floating ? -5 : 0)
        .animation(.easeInOut(duration: 1.75).repeatForever(autoreverses: true), value: floating)
        .onAppear { floating = true }
        .accessibilityHidden(true)
    }
}
