import AppKit
import SwiftUI

@main
struct LCDTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // 디자인 확인용: `LCDTimer --snapshot <폴더>` 로 실행하면 PNG만 만들고 종료한다.
        if let index = CommandLine.arguments.firstIndex(of: "--snapshot") {
            let folder = CommandLine.arguments[safe: index + 1] ?? "snapshots"
            Snapshot.renderAll(to: URL(fileURLWithPath: folder))
            exit(0)
        }
        // 빌드 스크립트용: `LCDTimer --icon <파일.png>` 로 1024px 앱 아이콘을 만들고 종료한다.
        if let index = CommandLine.arguments.firstIndex(of: "--icon") {
            let path = CommandLine.arguments[safe: index + 1] ?? "AppIcon.png"
            AppIconRenderer.render(to: URL(fileURLWithPath: path))
            exit(0)
        }
    }

    var body: some Scene {
        // 타이머 창은 AppDelegate가 직접 만든다. (메뉴와 ⌘Q는 SwiftUI 기본값을 쓴다)
        Settings { EmptyView() }
    }
}

/// 테두리 없는 창은 원래 키보드 입력을 받지 못하므로 받을 수 있게 한다.
final class TimerWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = TimerModel()
    private var window: TimerWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // `swift run`으로 실행해도 일반 앱처럼 Dock에 뜨고 앞으로 나오게 한다.
        NSApp.setActivationPolicy(.regular)

        let hosting = NSHostingView(rootView: ContentView(model: model).fixedSize())
        let window = TimerWindow(
            contentRect: NSRect(origin: .zero, size: hosting.fittingSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.contentView = hosting
        window.isOpaque = false
        window.backgroundColor = .clear              // 흰 둥근 틀 자체가 창이 된다
        window.hasShadow = true
        window.isMovableByWindowBackground = true    // 빈 곳을 끌어서 창 이동
        window.isReleasedWhenClosed = false
        window.center()
        window.makeKeyAndOrderFront(nil)
        self.window = window

        NSApp.activate(ignoringOtherApps: true)

        if ProcessInfo.processInfo.environment["LCD_DEBUG"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                let line = "DEBUG canBecomeKey=\(window.canBecomeKey) isKey=\(window.isKeyWindow) size=\(window.frame.size)\n"
                FileHandle.standardError.write(line.data(using: .utf8)!)
            }
        }
    }

    /// Dock 아이콘을 누르면 창을 다시 앞으로
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        window?.makeKeyAndOrderFront(nil)
        return true
    }
}

/// 여러 상태의 화면을 PNG로 저장한다.
@MainActor
enum Snapshot {
    static func renderAll(to folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let cases: [(String, TimerModel)] = [
            ("1-full-60min", TimerModel(duration: 3600)),
            ("2-running-60min", TimerModel(duration: 3600, remaining: 39 * 60)),
            ("3-hours-1h30m", TimerModel(duration: 5400, remaining: 50 * 60 + 7)),
            ("4-short-25min", TimerModel(duration: 1500, remaining: 4 * 60 + 59)),
        ]

        for (name, model) in cases {
            let renderer = ImageRenderer(content: ContentView(model: model, configuresWindow: false).padding(20))
            renderer.scale = 2
            guard let image = renderer.nsImage,
                  let tiff = image.tiffRepresentation,
                  let rep = NSBitmapImageRep(data: tiff),
                  let png = rep.representation(using: .png, properties: [:])
            else { continue }
            try? png.write(to: folder.appendingPathComponent("\(name).png"))
        }
    }
}
