import SwiftUI

/// 7세그먼트 LCD 숫자 표시.
///
/// 자리는 항상 `H . M M . S S` 다섯 칸으로 고정된다.
/// 분.초 모드에서는 시(H) 칸과 첫 번째 점이 꺼진 채(잔상만) 남아서
/// 표시 형식이 바뀌어도 숫자 위치와 창 크기가 변하지 않는다.
struct SevenSegmentView: View {
    /// 다섯 칸의 숫자. `nil`이면 그 칸은 꺼진다.
    let digits: [Int?]
    /// [시 뒤의 점, 분 뒤의 점]
    let dots: [Bool]

    var digitWidth: CGFloat = 30
    var digitHeight: CGFloat = 56
    var thickness: CGFloat = 6
    var spacing: CGFloat = 7
    var dotGap: CGFloat = 13
    /// 이탤릭 기울기 (높이 1당 x 이동량)
    var slant: CGFloat = 0.1

    /// 세그먼트 이름
    private enum Segment: CaseIterable {
        case a, b, c, d, e, f, g   // 위, 오른쪽 위, 오른쪽 아래, 아래, 왼쪽 아래, 왼쪽 위, 가운데
    }

    private static let map: [Int: Set<Segment>] = [
        0: [.a, .b, .c, .d, .e, .f],
        1: [.b, .c],
        2: [.a, .b, .g, .e, .d],
        3: [.a, .b, .g, .c, .d],
        4: [.f, .g, .b, .c],
        5: [.a, .f, .g, .c, .d],
        6: [.a, .f, .g, .e, .c, .d],
        7: [.a, .b, .c],
        8: Set(Segment.allCases),
        9: [.a, .b, .c, .d, .f, .g],
    ]

    private var totalWidth: CGFloat {
        digitWidth * 5 + spacing * 2 + dotGap * 2 + digitHeight * slant
    }

    var body: some View {
        Canvas { context, _ in
            var x: CGFloat = 0
            for index in 0..<5 {
                drawDigit(digits[safe: index] ?? nil, at: x, in: &context)
                x += digitWidth

                if index == 0 || index == 2 {
                    let isOn = dots[safe: index == 0 ? 0 : 1] ?? false
                    drawDot(isOn: isOn, centerX: x + dotGap / 2, in: &context)
                    x += dotGap
                } else if index < 4 {
                    x += spacing
                }
            }
        }
        .frame(width: totalWidth, height: digitHeight)
    }

    // MARK: - 그리기

    private func drawDigit(_ digit: Int?, at originX: CGFloat, in context: inout GraphicsContext) {
        let lit = digit.flatMap { Self.map[$0] } ?? []
        for segment in Segment.allCases {
            let path = segmentPath(segment, originX: originX)
            let color = lit.contains(segment) ? Palette.ink : Palette.ghost
            context.fill(path, with: .color(color))
        }
    }

    private func drawDot(isOn: Bool, centerX: CGFloat, in context: inout GraphicsContext) {
        let size = thickness
        let points = [
            CGPoint(x: centerX - size / 2, y: digitHeight - size),
            CGPoint(x: centerX + size / 2, y: digitHeight - size),
            CGPoint(x: centerX + size / 2, y: digitHeight),
            CGPoint(x: centerX - size / 2, y: digitHeight),
        ]
        context.fill(polygon(points), with: .color(isOn ? Palette.ink : Palette.ghost))
    }

    /// 양 끝이 뾰족한 육각형 세그먼트 하나의 경로
    private func segmentPath(_ segment: Segment, originX: CGFloat) -> Path {
        let t = thickness
        let gap: CGFloat = 1.2                  // 세그먼트 사이 틈
        let left = originX + t / 2
        let right = originX + digitWidth - t / 2
        let top = t / 2
        let middle = digitHeight / 2
        let bottom = digitHeight - t / 2

        switch segment {
        case .a: return horizontal(y: top, from: left, to: right, gap: gap)
        case .g: return horizontal(y: middle, from: left, to: right, gap: gap)
        case .d: return horizontal(y: bottom, from: left, to: right, gap: gap)
        case .f: return vertical(x: left, from: top, to: middle, gap: gap)
        case .b: return vertical(x: right, from: top, to: middle, gap: gap)
        case .e: return vertical(x: left, from: middle, to: bottom, gap: gap)
        case .c: return vertical(x: right, from: middle, to: bottom, gap: gap)
        }
    }

    private func horizontal(y: CGFloat, from x0: CGFloat, to x1: CGFloat, gap: CGFloat) -> Path {
        let h = thickness / 2
        let start = x0 + gap, end = x1 - gap
        return polygon([
            CGPoint(x: start, y: y),
            CGPoint(x: start + h, y: y - h),
            CGPoint(x: end - h, y: y - h),
            CGPoint(x: end, y: y),
            CGPoint(x: end - h, y: y + h),
            CGPoint(x: start + h, y: y + h),
        ])
    }

    private func vertical(x: CGFloat, from y0: CGFloat, to y1: CGFloat, gap: CGFloat) -> Path {
        let h = thickness / 2
        let start = y0 + gap, end = y1 - gap
        return polygon([
            CGPoint(x: x, y: start),
            CGPoint(x: x + h, y: start + h),
            CGPoint(x: x + h, y: end - h),
            CGPoint(x: x, y: end),
            CGPoint(x: x - h, y: end - h),
            CGPoint(x: x - h, y: start + h),
        ])
    }

    /// 점들을 이탤릭으로 기울여 닫힌 경로로 만든다 (아래쪽 기준으로 위로 갈수록 오른쪽).
    private func polygon(_ points: [CGPoint]) -> Path {
        var path = Path()
        let slanted = points.map { CGPoint(x: $0.x + (digitHeight - $0.y) * slant, y: $0.y) }
        path.addLines(slanted)
        path.closeSubpath()
        return path
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
