import SwiftUI

/// 회색 LCD 화면 하나. 안쪽 그림자와 회색 테두리를 가진다.
struct LCDPanel<Content: View>: View {
    private let content: Content
    private let radius: CGFloat = 6

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                shape.fill(
                    LinearGradient(
                        colors: [Palette.lcdTop, Palette.lcdBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            )
            // 안쪽 그림자: 화면이 틀 안으로 살짝 들어가 보이게
            .overlay(
                shape
                    .stroke(Color.black.opacity(0.35), lineWidth: 4)
                    .blur(radius: 2.5)
                    .offset(x: 0.5, y: 1.5)
                    .mask(shape)
            )
            .overlay(shape.strokeBorder(Color.black.opacity(0.22), lineWidth: 1))
            // 바깥 회색 테두리
            .padding(5)
            .background(
                RoundedRectangle(cornerRadius: radius + 4, style: .continuous)
                    .fill(Palette.bezel)
            )
    }
}
