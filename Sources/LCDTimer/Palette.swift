import SwiftUI

/// 앱 전체에서 쓰는 색상
enum Palette {
    /// LCD 화면 배경 (위쪽이 살짝 밝은 회색)
    static let lcdTop = Color(red: 0.66, green: 0.67, blue: 0.65)
    static let lcdBottom = Color(red: 0.56, green: 0.57, blue: 0.55)

    /// 켜진 세그먼트 / 막대
    static let ink = Color(red: 0.10, green: 0.10, blue: 0.09)
    /// 꺼진 세그먼트 / 막대 (LCD에 옅게 비치는 잔상)
    static let ghost = Color.black.opacity(0.06)

    /// 바깥 흰색 틀
    static let frameTop = Color(white: 0.98)
    static let frameBottom = Color(white: 0.91)
    /// LCD를 둘러싼 회색 테두리
    static let bezel = Color(white: 0.84)

    /// 버튼 아이콘
    static let icon = Color(white: 0.45)
    static let iconHover = Color(white: 0.20)
}
