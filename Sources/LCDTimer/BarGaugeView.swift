import SwiftUI

/// 왼쪽 LCD의 막대 게이지.
/// 왼쪽부터 `lit`개의 막대가 켜지고, 나머지는 옅은 잔상으로 남는다.
struct BarGaugeView: View {
    let lit: Int
    var total: Int = TimerModel.barCount
    var spacing: CGFloat = 3

    var body: some View {
        Canvas { context, size in
            let count = CGFloat(total)
            let barWidth = (size.width - spacing * (count - 1)) / count

            for index in 0..<total {
                let rect = CGRect(
                    x: CGFloat(index) * (barWidth + spacing),
                    y: 0,
                    width: barWidth,
                    height: size.height
                )
                let color = index < lit ? Palette.ink : Palette.ghost
                context.fill(Path(rect), with: .color(color))
            }
        }
    }
}
