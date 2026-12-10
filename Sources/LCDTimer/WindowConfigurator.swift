import AppKit
import SwiftUI

/// 화면이 올라가 있는 NSWindow에 "항상 위에 표시" 설정을 반영한다.
struct WindowConfigurator: NSViewRepresentable {
    let isPinned: Bool

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            view.window?.level = isPinned ? .floating : .normal
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        nsView.window?.level = isPinned ? .floating : .normal
    }
}
