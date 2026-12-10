import SwiftUI

/// 시/분/초를 정하는 작은 팝업
struct TimeSettingView: View {
    let initial: TimeInterval
    let onApply: (TimeInterval) -> Void
    let onCancel: () -> Void

    @State private var hours = 0
    @State private var minutes = 0
    @State private var seconds = 0

    private let presets: [(String, Int)] = [("5분", 5), ("25분", 25), ("60분", 60), ("90분", 90)]

    private var total: Int { hours * 3600 + minutes * 60 + seconds }

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .bottom, spacing: 6) {
                NumberColumn(label: "시", value: $hours, range: 0...9)
                colon
                NumberColumn(label: "분", value: $minutes, range: 0...59)
                colon
                NumberColumn(label: "초", value: $seconds, range: 0...59)
            }

            HStack(spacing: 6) {
                ForEach(presets, id: \.1) { title, mins in
                    Button(title) {
                        hours = mins / 60
                        minutes = mins % 60
                        seconds = 0
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            HStack {
                Spacer()
                Button("취소", action: onCancel)
                    .keyboardShortcut(.cancelAction)
                Button("확인") { onApply(TimeInterval(total)) }
                    .keyboardShortcut(.defaultAction)
                    .disabled(total == 0)
            }
            .controlSize(.small)
        }
        .padding(16)
        .frame(width: 250)
        .onAppear {
            let value = Int(initial)
            hours = value / 3600
            minutes = (value % 3600) / 60
            seconds = value % 60
        }
    }

    private var colon: some View {
        Text(":")
            .font(.system(size: 22, weight: .light, design: .monospaced))
            .foregroundStyle(.secondary)
            .padding(.bottom, 26)
    }
}

/// 위/아래 화살표와 직접 입력 칸이 있는 숫자 한 묶음
private struct NumberColumn: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)

            arrow("chevron.up") { value = value >= range.upperBound ? range.lowerBound : value + 1 }

            TextField("", value: Binding(
                get: { value },
                set: { value = min(max($0, range.lowerBound), range.upperBound) }
            ), format: .number)
            .textFieldStyle(.plain)
            .multilineTextAlignment(.center)
            .font(.system(size: 22, weight: .light, design: .monospaced))
            .frame(width: 44)

            arrow("chevron.down") { value = value <= range.lowerBound ? range.upperBound : value - 1 }
        }
    }

    private func arrow(_ name: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Palette.icon)
                .frame(width: 44, height: 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
