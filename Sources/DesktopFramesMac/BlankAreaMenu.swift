import AppKit
import SwiftUI

/// 分区空白处的右键菜单（AppKit 菜单，和访达窗口空白处一样能挂「从 iPhone 导入」）。
/// 只接右键和 ⌃ 点击：左键点击、拖动、滚动都穿透给后面的 SwiftUI 手势（框选、取消选择、拖分区）。
struct BlankAreaMenuHost: NSViewRepresentable {
    struct Callbacks {
        var menu: () -> NSMenu
        /// 「从 iPhone 导入」存到哪个文件夹；nil = 没有这一项（非文件夹分区）
        var importFolder: () -> URL?
        var saveImport: (NSPasteboard, URL) -> Bool
    }

    var callbacks: Callbacks

    func makeNSView(context: Context) -> BlankAreaMenuNSView {
        let view = BlankAreaMenuNSView()
        view.callbacks = callbacks
        return view
    }

    func updateNSView(_ view: BlankAreaMenuNSView, context: Context) {
        view.callbacks = callbacks
    }
}

final class BlankAreaMenuNSView: NSView {
    var callbacks: BlankAreaMenuHost.Callbacks?

    /// 只在右键（或 ⌃ 左键）时接住事件，其余一律让给后面的视图。
    static func takesEvent(_ event: NSEvent?) -> Bool {
        guard let event else { return false }
        switch event.type {
        case .rightMouseDown, .rightMouseUp:
            return true
        case .leftMouseDown:
            return event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .control
        default:
            return false
        }
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        guard Self.takesEvent(NSApp.currentEvent) else { return nil }
        return super.hitTest(point)
    }

    override func rightMouseDown(with event: NSEvent) {
        window?.makeKey()
        guard let menu = callbacks?.menu() else { return }
        NSMenu.popUpContextMenu(menu, with: event, for: self)
    }

    override func mouseDown(with event: NSEvent) {
        // 走到这里只可能是 ⌃ 点击（hitTest 已过滤），当右键处理
        rightMouseDown(with: event)
    }

    override func menu(for event: NSEvent) -> NSMenu? { callbacks?.menu() }

    // 「从 iPhone 导入」：不往外送东西，只接收照片 / 扫描件（PDF）存进关联文件夹
    override func validRequestor(forSendType sendType: NSPasteboard.PasteboardType?, returnType: NSPasteboard.PasteboardType?) -> Any? {
        if sendType == nil, let returnType, callbacks?.importFolder() != nil,
           returnType == .pdf || NSImage.imageTypes.contains(returnType.rawValue) {
            return self
        }
        return super.validRequestor(forSendType: sendType, returnType: returnType)
    }
}

extension BlankAreaMenuNSView: @preconcurrency NSServicesMenuRequestor {
    func writeSelection(to pboard: NSPasteboard, types: [NSPasteboard.PasteboardType]) -> Bool { false }

    func readSelection(from pboard: NSPasteboard) -> Bool {
        guard let folder = callbacks?.importFolder() else { return false }
        return callbacks?.saveImport(pboard, folder) ?? false
    }
}
