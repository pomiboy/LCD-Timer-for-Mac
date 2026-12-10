import SwiftUI

struct ContentView: View {
    @Bindable var model: TimerModel
    /// 스냅샷 렌더링 때는 실제 창이 없으므로 끈다
    var configuresWindow = true
    @State private var isSettingTime = false

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 14) {
                LCDPanel {
                    BarGaugeView(lit: model.litBars)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                }
                .frame(width: 520)

                LCDPanel {
                    SevenSegmentView(digits: model.displayDigits, dots: model.displayDots)
                }
                .frame(width: 250)
            }
            .frame(height: 118)

            // 버튼 줄
            HStack(spacing: 6) {
                Spacer()
                IconButton(systemName: model.isPinned ? "pin.fill" : "pin", help: "항상 위에 표시") {
                    model.isPinned.toggle()
                }
                IconButton(systemName: "timer", help: "시간 설정") {
                    isSettingTime = true
                }
                .popover(isPresented: $isSettingTime, arrowEdge: .bottom) {
                    TimeSettingView(
                        initial: model.duration,
                        onApply: { seconds in
                            model.setDuration(seconds)
                            isSettingTime = false
                        },
                        onCancel: { isSettingTime = false }
                    )
                }
                IconButton(systemName: "arrow.counterclockwise", help: "리셋 (R)") {
                    model.reset()
                }
                .keyboardShortcut("r", modifiers: [])
                IconButton(systemName: model.isRunning ? "pause.fill" : "play.fill", help: "시작 / 일시정지 (스페이스)") {
                    model.toggle()
                }
                .keyboardShortcut(.space, modifiers: [])
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(
                    colors: [Palette.frameTop, Palette.frameBottom],
                    startPoint: .top,
                    endPoint: .bottom
                ))
        )
        .background {
            if configuresWindow { WindowConfigurator(isPinned: model.isPinned) }
        }
    }
}

/// 테두리 없는 작은 회색 아이콘 버튼
struct IconButton: View {
    let systemName: String
    let help: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isHovering ? Palette.iconHover : Palette.icon)
                .frame(width: 28, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
        .onHover { isHovering = $0 }
    }
}
