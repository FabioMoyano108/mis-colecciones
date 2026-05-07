import SwiftUI

struct StarRatingView: View {
    var rating: Double
    var interactive: Bool
    var onRatingChanged: ((Double) -> Void)?

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { index in
                ZStack {
                    // Estrella vacía de fondo
                    Image(systemName: "star")
                        .foregroundColor(.green)
                        .font(.system(size: interactive ? 28 : 18))
                    
                    // Estrella llena con clip
                    Image(systemName: "star.fill")
                        .foregroundColor(.green)
                        .font(.system(size: interactive ? 28 : 18))
                        .mask(
                            GeometryReader { geometry in
                                Rectangle()
                                    .frame(width: fillWidth(for: index, in: geometry.size.width))
                            }
                        )
                }
                .overlay(
                    GeometryReader { geometry in
                        HStack(spacing: 0) {
                            // Mitad izquierda
                            Color.clear
                                .frame(width: geometry.size.width / 2)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if interactive {
                                        onRatingChanged?(Double(index) - 0.5)
                                    }
                                }
                            // Mitad derecha
                            Color.clear
                                .frame(width: geometry.size.width / 2)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if interactive {
                                        onRatingChanged?(Double(index))
                                    }
                                }
                        }
                    }
                )
            }
        }
    }

    func fillWidth(for index: Int, in totalWidth: CGFloat) -> CGFloat {
        let threshold = Double(index)
        if rating >= threshold {
            return totalWidth
        } else if rating >= threshold - 0.5 {
            return totalWidth / 2
        } else {
            return 0
        }
    }
}
