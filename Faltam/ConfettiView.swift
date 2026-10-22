import SwiftUI

struct ConfettiView: View {
    var active: Bool
    var colors: [Color]
    @State private var pieces: [Piece] = []

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(piece.color)
                        .frame(width: 8, height: 14)
                        .rotationEffect(.degrees(piece.spin))
                        .position(x: piece.x * geo.size.width, y: piece.y * geo.size.height)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: active) { _, isActive in
            guard isActive else { return }
            pieces = (0..<42).map { index in
                Piece(
                    id: index,
                    x: Double.random(in: 0.05...0.95),
                    y: -0.1,
                    spin: Double.random(in: 0...360),
                    color: colors.isEmpty ? .accentColor : colors[index % colors.count]
                )
            }
            withAnimation(.easeIn(duration: 2.6)) {
                for index in pieces.indices {
                    pieces[index].y = Double.random(in: 0.85...1.2)
                    pieces[index].spin += Double.random(in: 180...720)
                }
            }
        }
    }

    private struct Piece: Identifiable {
        var id: Int
        var x: Double
        var y: Double
        var spin: Double
        var color: Color
    }
}
