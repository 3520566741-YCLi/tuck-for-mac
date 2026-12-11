import AppKit
import DesktopFramesCore
import SwiftUI
import UniformTypeIdentifiers

// 访达右键菜单里 Tuck 原来没有的几项：「自定义文件夹…」「标签…」「从 iPhone 导入」「快速操作」。
// 原则：能用系统的就用系统的。颜色、符号、表情全部写在文件夹本身（和访达改的是同一份数据），
// Tuck 不在布局里另存，所以文件夹拖回桌面、拷到别处，访达里看到的还是一样。

// MARK: - 读写文件夹的颜色 / 符号 / 表情

@MainActor
enum FolderStyleIO {
    static func color(of url: URL) -> Int? {
        FolderStyle.folderColor(of: FinderTags.tagNames(of: url), colorNames: NSWorkspace.shared.fileLabels)
    }

    static func glyph(of url: URL) -> FolderStyle.Glyph? {
        readAttribute(url, FolderStyle.glyphAttribute).flatMap(FolderStyle.Glyph.init(data:))
    }

    /// 只写真的变了的部分。颜色用公开的标签接口（保留用户别的标签）；符号 / 表情写访达同款扩展属性。
    static func apply(color: Int?, glyph: FolderStyle.Glyph?, to url: URL) throws {
        // 只写真正的文件夹本身：不是文件夹、是替身 / 链接（会写到别处去）就不动
        let values = try url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey, .isPackageKey])
        guard values.isDirectory == true, values.isSymbolicLink != true, values.isPackage != true else {
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(ENOTDIR))
        }
        let labels = NSWorkspace.shared.fileLabels
        let tags = FinderTags.tagNames(of: url)
        let newTags = FolderStyle.settingColor(color, in: tags, colorNames: labels)
        if newTags != tags {
            try (url as NSURL).setResourceValue(newTags, forKey: .tagNamesKey)
        }
        if glyph != self.glyph(of: url) {
            if let glyph {
                try writeAttribute(url, FolderStyle.glyphAttribute, glyph.data)
                let info = FolderStyle.settingCustomIconFlag(true, in: readAttribute(url, finderInfo))
                try writeAttribute(url, finderInfo, info)
            } else {
                removexattr(url.path, FolderStyle.glyphAttribute, XATTR_NOFOLLOW)
                // 文件夹自己贴过图（Icon\r）时那个标志还要留着
                let hasIconFile = FileManager.default.fileExists(atPath: url.appendingPathComponent("Icon\r").path)
                if !hasIconFile, let old = readAttribute(url, finderInfo) {
                    let info = FolderStyle.settingCustomIconFlag(false, in: old)
                    if FolderStyle.isEmptyFinderInfo(info) {
                        removexattr(url.path, finderInfo, XATTR_NOFOLLOW)
                    } else {
                        try writeAttribute(url, finderInfo, info)
                    }
                }
            }
        }
        FinderTags.invalidate(url)
    }

    private static let finderInfo = "com.apple.FinderInfo"

    private static func readAttribute(_ url: URL, _ name: String) -> Data? {
        let size = getxattr(url.path, name, nil, 0, 0, XATTR_NOFOLLOW)
        guard size > 0 else { return nil }
        var data = Data(count: size)
        let read = data.withUnsafeMutableBytes { getxattr(url.path, name, $0.baseAddress, size, 0, XATTR_NOFOLLOW) }
        return read == size ? data : nil
    }

    private static func writeAttribute(_ url: URL, _ name: String, _ data: Data) throws {
        let result = data.withUnsafeBytes { setxattr(url.path, name, $0.baseAddress, data.count, 0, XATTR_NOFOLLOW) }
        if result != 0 { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
    }
}

// MARK: - 「自定义文件夹…」面板

/// 访达同款「自定义文件夹」：颜色（无 + 7 色，就是颜色标签）、符号、表情。点「完成」才写进文件夹。
struct CustomizeFolderView: View {
    let folderName: String
    @State var color: Int?
    @State var glyph: FolderStyle.Glyph?
    @State private var mode: Mode
    @State private var emojiText: String
    /// 系统画好的预览（和访达同一来源）。换选择时先留着上一张，新的画好再换，不闪。
    @State private var previewImage: NSImage?
    let preview: (Int?, FolderStyle.Glyph?) async -> NSImage?
    let done: (Int?, FolderStyle.Glyph?) -> Void
    let cancel: () -> Void

    enum Mode: Hashable { case symbol, emoji }

    init(folderName: String, color: Int?, glyph: FolderStyle.Glyph?,
         preview: @escaping (Int?, FolderStyle.Glyph?) async -> NSImage?,
         done: @escaping (Int?, FolderStyle.Glyph?) -> Void, cancel: @escaping () -> Void) {
        self.folderName = folderName
        _color = State(initialValue: color)
        _glyph = State(initialValue: glyph)
        if case .emoji(let e) = glyph {
            _mode = State(initialValue: .emoji)
            _emojiText = State(initialValue: e)
        } else {
            _mode = State(initialValue: .symbol)
            _emojiText = State(initialValue: "")
        }
        self.preview = preview
        self.done = done
        self.cancel = cancel
    }

    /// 访达菜单里的颜色顺序：红 橙 黄 绿 蓝 紫 灰。
    static let colorOrder = FinderTags.menuOrder

    /// 常用 SF 符号（访达面板里那一类：文件夹常见用途）。
    static let symbols = [
        "star.fill", "heart.fill", "bookmark.fill", "flag.fill", "bell.fill", "tag.fill",
        "house.fill", "briefcase.fill", "folder.fill", "doc.text.fill", "book.fill", "graduationcap.fill",
        "photo.fill", "camera.fill", "film.fill", "music.note", "mic.fill", "gamecontroller.fill",
        "paintbrush.fill", "pencil", "hammer.fill", "wrench.and.screwdriver.fill", "terminal.fill", "chevron.left.forwardslash.chevron.right",
        "cloud.fill", "globe", "airplane", "car.fill", "cart.fill", "creditcard.fill",
        "person.fill", "person.2.fill", "envelope.fill", "phone.fill", "calendar", "clock.fill",
        "lock.fill", "key.fill", "shippingbox.fill", "archivebox.fill", "tray.full.fill", "trash.fill",
        "leaf.fill", "pawprint.fill", "sun.max.fill", "moon.fill", "bolt.fill", "flame.fill",
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(nsImage: previewImage ?? NSWorkspace.shared.icon(for: .folder))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 72, height: 72)
                    // 每次改颜色 / 符号 / 表情都让系统重画一张（攒 60ms，连点只画最后一次）
                    .task(id: "\(color ?? 0)|\(glyph.map { String(decoding: $0.data, as: UTF8.self) } ?? "")") {
                        try? await Task.sleep(for: .milliseconds(60))
                        guard !Task.isCancelled else { return }
                        if let image = await preview(color, glyph), !Task.isCancelled {
                            previewImage = image
                        }
                    }
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("自定义文件夹", "Customize Folder"))
                        .font(.system(size: 13, weight: .semibold))
                    Text(folderName)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(L("颜色", "Color")).font(.system(size: 12)).foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    colorButton(nil)
                    ForEach(Self.colorOrder, id: \.self) { colorButton($0) }
                }
            }

            Picker("", selection: $mode) {
                Text(L("符号", "Symbol")).tag(Mode.symbol)
                Text(L("表情", "Emoji")).tag(Mode.emoji)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            if mode == .symbol {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(30), spacing: 6), count: 8), spacing: 6) {
                    ForEach(Self.symbols, id: \.self) { name in
                        let selected = glyph == .symbol(name)
                        Button { glyph = selected ? nil : .symbol(name) } label: {
                            Image(systemName: name)
                                .font(.system(size: 14))
                                .frame(width: 30, height: 28)
                                .background(RoundedRectangle(cornerRadius: 6).fill(selected ? Color.accentColor.opacity(0.22) : Color.primary.opacity(0.06)))
                                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 1.3))
                        }
                        .buttonStyle(.plain)
                        .help(name)
                    }
                }
            } else {
                HStack(spacing: 8) {
                    TextField(L("输入或选一个表情", "Type or pick an emoji"), text: $emojiText)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 16))
                        .frame(width: 150)
                        .onChange(of: emojiText) { _, new in
                            // 只留第一个字符（一个表情）
                            let first = new.first.map(String.init) ?? ""
                            if first != new { emojiText = first }
                            glyph = first.isEmpty ? nil : .emoji(first)
                        }
                    Button(L("表情与符号…", "Emoji & Symbols…")) {
                        NSApp.orderFrontCharacterPalette(nil)
                    }
                }
            }

            HStack {
                Button(L("恢复默认", "Restore Default")) {
                    color = nil
                    glyph = nil
                    emojiText = ""
                }
                .disabled(color == nil && glyph == nil)
                Spacer()
                Button(L("取消", "Cancel"), action: cancel)
                    .keyboardShortcut(.cancelAction)
                Button(L("完成", "Done")) { done(color, glyph) }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(width: 336)
    }

    private func colorButton(_ index: Int?) -> some View {
        let selected = color == index
        return Button { color = index } label: {
            ZStack {
                if let index {
                    Circle().fill(Color(nsColor: FinderTags.color(for: index)))
                } else {
                    Circle().strokeBorder(Color.primary.opacity(0.35), lineWidth: 1)
                    Image(systemName: "nosign").font(.system(size: 11)).foregroundStyle(.secondary)
                }
            }
            .frame(width: 20, height: 20)
            .padding(3)
            .overlay(Circle().strokeBorder(selected ? Color.primary.opacity(0.8) : .clear, lineWidth: 1.6))
        }
        .buttonStyle(.plain)
        .help(index.flatMap(FinderTags.name(for:)) ?? L("无", "None"))
    }
}

// MARK: - 「标签…」面板（文件）

struct TagEditorView: View {
    let fileName: String
    @State var text: String
    let done: ([String]) -> Void
    let cancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("标签", "Tags")).font(.system(size: 13, weight: .semibold))
            Text(fileName).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
            TextField(L("用逗号分隔，例如：工作, 红色", "Separate with commas, e.g. Work, Red"), text: $text)
                .textFieldStyle(.roundedBorder)
            HStack(spacing: 6) {
                ForEach(FinderTags.menuOrder, id: \.self) { index in
                    if let name = FinderTags.name(for: index) {
                        Button { toggle(name) } label: {
                            HStack(spacing: 4) {
                                Circle().fill(Color(nsColor: FinderTags.color(for: index))).frame(width: 9, height: 9)
                                Text(name).font(.system(size: 11))
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            HStack {
                Spacer()
                Button(L("取消", "Cancel"), action: cancel).keyboardShortcut(.cancelAction)
                Button(L("完成", "Done")) { done(Self.parse(text)) }.keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(width: 380)
    }

    private func toggle(_ name: String) {
        var tags = Self.parse(text)
        if let i = tags.firstIndex(of: name) { tags.remove(at: i) } else { tags.append(name) }
        text = tags.joined(separator: ", ")
    }

    static func parse(_ text: String) -> [String] {
        var seen = Set<String>()
        return text.split(whereSeparator: { $0 == "," || $0 == "，" })
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }
}

/// 小浮动面板（不是模态，不挡其它软件）。同一时间只开一个。
@MainActor
final class SmallPanel {
    static var current: NSPanel?

    static func show<V: View>(_ view: V, title: String) {
        current?.close()
        // 和访达的「自定义文件夹」一样是不带红黄绿按钮的小面板：Esc = 取消，回车 = 完成
        let panel = NSPanel(contentRect: .zero, styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
        panel.title = title
        for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            panel.standardWindowButton(button)?.isHidden = true
        }
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.contentViewController = NSHostingController(rootView: view)
        panel.center()
        current = panel
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
    }

    static func close() {
        current?.close()
        current = nil
    }
}

extension ZoneWindowManager {
    /// 右键「自定义文件夹…」（macOS 26 起才有，和访达一致）。
    func customizeFolder(_ url: URL) {
        let view = CustomizeFolderView(
            folderName: url.lastPathComponent,
            color: FolderStyleIO.color(of: url),
            glyph: FolderStyleIO.glyph(of: url),
            preview: { [filled = FinderTags.folderHasContent(url)] color, glyph in
                await FolderPreview.image(color: color, glyph: glyph, filled: filled)
            },
            done: { [weak self] color, glyph in
                SmallPanel.close()
                do {
                    try FolderStyleIO.apply(color: color, glyph: glyph, to: url)
                } catch {
                    self?.inform(title: L("无法自定义这个文件夹", "Couldn't customize the folder"), text: error.localizedDescription)
                }
                self?.model.objectWillChange.send()
            },
            cancel: { SmallPanel.close() }
        )
        SmallPanel.show(view, title: L("自定义文件夹", "Customize Folder"))
    }

    /// 右键「标签…」（文件）：编辑这个文件的全部标签。
    func editTags(_ urls: [URL]) {
        guard let first = urls.first else { return }
        let current = urls.count == 1 ? FinderTags.tagNames(of: first) : []
        let name = urls.count == 1 ? first.lastPathComponent : L("\(urls.count) 个项目", "\(urls.count) Items")
        let view = TagEditorView(
            fileName: name,
            text: current.joined(separator: ", "),
            done: { [weak self] tags in
                SmallPanel.close()
                for url in urls {
                    try? (url as NSURL).setResourceValue(tags, forKey: .tagNamesKey)
                    FinderTags.invalidate(url)
                }
                self?.model.objectWillChange.send()
            },
            cancel: { SmallPanel.close() }
        )
        SmallPanel.show(view, title: L("标签", "Tags"))
    }

    /// 「从 iPhone 导入」收到的照片 / 扫描件存进文件夹（不覆盖已有文件）。
    func saveImported(from pboard: NSPasteboard, into folder: URL) -> Bool {
        let existing = Set((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
        let stamp = Self.importStamp()
        let data: Data
        let base: String
        let ext: String
        if let pdf = pboard.data(forType: .pdf) {
            data = pdf; base = L("扫描件 \(stamp)", "Scan \(stamp)"); ext = "pdf"
        } else if let jpeg = pboard.data(forType: NSPasteboard.PasteboardType(UTType.jpeg.identifier)) {
            data = jpeg; base = L("照片 \(stamp)", "Photo \(stamp)"); ext = "jpeg"
        } else if let png = pboard.data(forType: .png) {
            data = png; base = L("速绘 \(stamp)", "Sketch \(stamp)"); ext = "png"
        } else if let image = NSImage(pasteboard: pboard), let tiff = image.tiffRepresentation,
                  let jpeg = NSBitmapImageRep(data: tiff)?.representation(using: .jpeg, properties: [.compressionFactor: 0.9]) {
            data = jpeg; base = L("照片 \(stamp)", "Photo \(stamp)"); ext = "jpeg"
        } else {
            return false
        }
        let name = FolderStyle.uniqueName(base: base, ext: ext, existing: existing)
        let target = folder.appendingPathComponent(name)
        do {
            try data.write(to: target, options: .withoutOverwriting)
        } catch {
            inform(title: L("没能存下导入的内容", "Couldn't save the import"), text: error.localizedDescription)
            return false
        }
        model.objectWillChange.send()
        return true
    }

    private static func importStamp() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return f.string(from: Date())
    }
}

/// 面板里的预览：在临时目录里建一个同样状态的文件夹（目标有内容就放一个文件，白色纸张边一致），
/// 写上同样的颜色标签 + 符号 / 表情，让系统画——和访达、和分区里的图标是同一来源。画完即删，不碰用户的文件夹。
@MainActor
enum FolderPreview {
    private static var clearedStale = false

    static func image(color: Int?, glyph: FolderStyle.Glyph?, filled: Bool) async -> NSImage? {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("TuckFolderPreview", isDirectory: true)
        // 第一次用时清掉上次异常退出留下的预览文件夹（只在 Tuck 自己的临时目录里）
        if !clearedStale {
            clearedStale = true
            try? fm.removeItem(at: root)
        }
        // 每次一个新文件夹：系统按路径缓存缩略图，复用同一路径可能拿到上一次的样子
        let box = root.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let dir = box.appendingPathComponent(L("预览", "Preview"), isDirectory: true)
        defer { try? fm.removeItem(at: box) }
        do {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
            if filled { fm.createFile(atPath: dir.appendingPathComponent("preview.txt").path, contents: Data()) }
            try FolderStyleIO.apply(color: color, glyph: glyph, to: dir)
        } catch {
            return nil
        }
        return await withCheckedContinuation { (continuation: CheckedContinuation<NSImage?, Never>) in
            SystemIcon.request(url: dir, px: 72) { continuation.resume(returning: $0) }
        }
    }
}

// MARK: - 「快速操作」

/// 用户自己做的快速操作（自动操作 / 快捷指令放进 ~/Library/Services 的 .workflow），按选中文件的类型过滤，
/// 用系统「服务」机制执行（NSPerformService）。系统自带的那几个（旋转、标记、创建 PDF 等）是访达私有的扩展，
/// 第三方 App 拿不到，所以不列。最后一项「自定…」打开系统设置里管理它们的地方。
@MainActor
enum QuickActions {
    struct Action { let title: String; let serviceName: String }

    static func available(for urls: [URL]) -> [Action] {
        let dirs = [
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Services"),
            URL(fileURLWithPath: "/Library/Services"),
        ]
        let types = urls.compactMap { (try? $0.resourceValues(forKeys: [.contentTypeKey]))?.contentType }
        var result: [Action] = []
        for dir in dirs {
            let bundles = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
            for bundle in bundles where bundle.pathExtension == "workflow" {
                let plist = bundle.appendingPathComponent("Contents/Info.plist")
                guard let dict = NSDictionary(contentsOf: plist) as? [String: Any],
                      let services = dict["NSServices"] as? [[String: Any]] else { continue }
                for service in services {
                    guard let menu = service["NSMenuItem"] as? [String: Any],
                          let name = menu["default"] as? String else { continue }
                    let sendFiles = service["NSSendFileTypes"] as? [String] ?? []
                    guard !sendFiles.isEmpty, accepts(sendFiles, types: types, count: urls.count) else { continue }
                    result.append(Action(title: name, serviceName: name))
                }
            }
        }
        return result.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    private static func accepts(_ sendFiles: [String], types: [UTType], count: Int) -> Bool {
        guard types.count == count else { return false }
        let accepted = sendFiles.compactMap { UTType($0) }
        return types.allSatisfy { type in accepted.contains { type.conforms(to: $0) } }
    }

    static func perform(_ action: Action, on urls: [URL]) {
        let pboard = NSPasteboard(name: NSPasteboard.Name("TuckQuickAction-\(UUID().uuidString)"))
        pboard.clearContents()
        pboard.writeObjects(urls.map { $0 as NSURL })
        pboard.setPropertyList(urls.map(\.path), forType: NSPasteboard.PasteboardType("NSFilenamesPboardType"))
        _ = NSPerformService(action.serviceName, pboard)
    }

    static func menu(for urls: [URL]) -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        for action in available(for: urls) {
            menu.addItem(ClosureMenuItem(action.title) { perform(action, on: urls) })
        }
        if !menu.items.isEmpty { menu.addItem(.separator()) }
        menu.addItem(ClosureMenuItem(L("自定…", "Customize…")) {
            if let url = URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences") {
                NSWorkspace.shared.open(url)
            }
        })
        return menu
    }
}

// MARK: - 系统画的图标（Quick Look）

import QuickLookThumbnailing

@MainActor
enum SystemIcon {
    /// 让系统画这个文件 / 文件夹的图标（和访达同一来源）。回调在主线程。
    static func request(url: URL, px: CGFloat, completion: @escaping @MainActor (NSImage?) -> Void) {
        let request = QLThumbnailGenerator.Request(
            fileAt: url, size: CGSize(width: px, height: px), scale: 2, representationTypes: .icon
        )
        QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { representation, _ in
            let cgImage = representation?.cgImage
            Task { @MainActor in
                completion(cgImage.map { NSImage(cgImage: $0, size: NSSize(width: px, height: px)) })
            }
        }
    }
}
