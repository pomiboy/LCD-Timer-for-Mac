import AppKit
import SwiftUI

/// 앱 아이콘 디자인.
/// 256pt 기준으로 그리고 4배로 렌더링해서 1024px PNG를 만든다.
/// macOS 아이콘 규격대로 1024 캔버스 안에 824px 둥근 사각형을 둔다.
struct AppIconView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 46, style: .continuous)
                .fill(LinearGradient(
                    colors: [Palette.frameTop, Color(white: 0.86)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .overlay(
                    RoundedRectangle(cornerRadius: 46, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.08), lineWidth: 0.75)
                )
                .frame(width: 206, height: 206)
                .shadow(color: .black.opacity(0.28), radius: 5, y: 3)

            VStack(spacing: 10) {
                LCDPanel {
                    BarGaugeView(lit: 7, total: 10, spacing: 3)
                        .padding(9)
                }
                .frame(width: 166, height: 80)

                LCDPanel {
                    SevenSegmentView(
                        digits: [nil, 2, 5, 0, 0],
                        dots: [false, true],
                        digitWidth: 20,
                        digitHeight: 36,
                        thickness: 4.5,
                        spacing: 4.5,
                        dotGap: 9
                    )
                }
                .frame(width: 166, height: 58)
            }
        }
        .frame(width: 256, height: 256)
    }
}

@MainActor
enum AppIconRenderer {
    static func render(to url: URL) {
        let renderer = ImageRenderer(content: AppIconView())
        renderer.scale = 4
        guard let image = renderer.nsImage,
              let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:])
        else {
            FileHandle.standardError.write("아이콘 렌더링 실패\n".data(using: .utf8)!)
            exit(1)
        }
        try? png.write(to: url)
    }
}
