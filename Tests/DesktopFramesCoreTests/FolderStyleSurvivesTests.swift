import Foundation
import Testing
@testable import DesktopFramesCore

/// 在 Tuck 里给文件夹改的颜色 / 符号 / 表情写在文件夹本身：Tuck 的移动、复制（⌘D）、拷贝进别的文件夹
/// 之后都要还在（拖回桌面就是一次移动），访达里看到的才一样。
@Suite("自定义文件夹的属性跟着文件夹走")
struct FolderStyleSurvivesTests {
    static let tags = ["工作", "红色\n6"]
    static let glyph = FolderStyle.Glyph.symbol("star.fill")

    private func makeRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("FolderStyle-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    /// 造一个带颜色标签、符号、自定义图标标志、里面有文件的文件夹。
    static func makeStyledFolder(in parent: URL) throws -> URL {
        let folder = parent.appendingPathComponent("项目", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: folder.appendingPathComponent("说明.txt"))
        let tagData = try PropertyListSerialization.data(fromPropertyList: tags, format: .binary, options: 0)
        try set(folder, "com.apple.metadata:_kMDItemUserTags", tagData)
        try set(folder, FolderStyle.glyphAttribute, glyph.data)
        try set(folder, "com.apple.FinderInfo", FolderStyle.settingCustomIconFlag(true, in: nil))
        return folder
    }

    static func set(_ url: URL, _ name: String, _ data: Data) throws {
        let r = data.withUnsafeBytes { setxattr(url.path, name, $0.baseAddress, data.count, 0, 0) }
        #expect(r == 0, "setxattr \(name)")
    }

    static func get(_ url: URL, _ name: String) -> Data? {
        let size = getxattr(url.path, name, nil, 0, 0, 0)
        guard size > 0 else { return nil }
        var data = Data(count: size)
        _ = data.withUnsafeMutableBytes { getxattr(url.path, name, $0.baseAddress, size, 0, 0) }
        return data
    }

    static func expectStyled(_ folder: URL, sourceLocation: SourceLocation = #_sourceLocation) {
        let tagData = get(folder, "com.apple.metadata:_kMDItemUserTags")
        let decoded = tagData.flatMap { try? PropertyListSerialization.propertyList(from: $0, format: nil) as? [String] }
        #expect(decoded == tags, "颜色标签", sourceLocation: sourceLocation)
        #expect(get(folder, FolderStyle.glyphAttribute).flatMap(FolderStyle.Glyph.init(data:)) == glyph, "符号", sourceLocation: sourceLocation)
        let info = get(folder, "com.apple.FinderInfo")
        #expect(info.map { $0[FolderStyle.customIconByte] & FolderStyle.customIconBit != 0 } == true, "自定义图标标志", sourceLocation: sourceLocation)
        #expect(FileManager.default.fileExists(atPath: folder.appendingPathComponent("说明.txt").path), "里面的文件", sourceLocation: sourceLocation)
    }

    @Test("同一块盘上移动（拖回桌面 / 移进文件夹）")
    func move() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let folder = try Self.makeStyledFolder(in: root)
        let desk = root.appendingPathComponent("桌面", isDirectory: true)
        try FileManager.default.createDirectory(at: desk, withIntermediateDirectories: true)
        _ = try FileOperationService().move(item: folder, into: desk, policy: .keepBoth)
        Self.expectStyled(desk.appendingPathComponent("项目"))
    }

    @Test("拷贝进别的文件夹、复制（⌘D）")
    func copyAndDuplicate() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let folder = try Self.makeStyledFolder(in: root)
        let other = root.appendingPathComponent("别处", isDirectory: true)
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let service = FileOperationService()
        _ = try service.copyDetailed(item: folder, into: other, policy: .keepBoth)
        Self.expectStyled(other.appendingPathComponent("项目"))
        let dup = try service.duplicate(item: folder, to: service.duplicateDestination(for: folder))
        Self.expectStyled(dup)
        Self.expectStyled(folder)
    }
}

/// 跨盘移动（两个小 APFS 磁盘映像）：需要 TUCK_SLOW_TESTS=1。
@Suite("自定义文件夹跨盘移动（需 TUCK_SLOW_TESTS=1）", .enabled(if: ProcessInfo.processInfo.environment["TUCK_SLOW_TESTS"] == "1"))
struct FolderStyleCrossVolumeTests {
    private func sh(_ args: [String]) throws {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: args[0])
        p.arguments = Array(args.dropFirst())
        p.standardOutput = FileHandle.nullDevice
        try p.run(); p.waitUntilExit()
        #expect(p.terminationStatus == 0, "\(args.joined(separator: " "))")
    }

    @Test("跨盘移动后颜色 / 符号还在")
    func crossVolumeMove() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("FolderStyleXV-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        var mounts: [URL] = []
        defer {
            for m in mounts { try? sh(["/usr/bin/hdiutil", "detach", "-quiet", "-force", m.path]) }
            try? FileManager.default.removeItem(at: root)
        }
        for name in ["a", "b"] {
            try sh(["/usr/bin/hdiutil", "create", "-quiet", "-size", "20m", "-type", "SPARSE", "-fs", "APFS",
                    "-volname", "TuckXV\(name)", root.appendingPathComponent(name).path])
            let mount = root.appendingPathComponent("vol-\(name)")
            try sh(["/usr/bin/hdiutil", "attach", "-quiet", "-nobrowse", "-mountpoint", mount.path,
                    root.appendingPathComponent("\(name).sparseimage").path])
            mounts.append(mount)
        }
        let folder = try FolderStyleSurvivesTests.makeStyledFolder(in: mounts[0])
        _ = try FileOperationService().move(item: folder, into: mounts[1], policy: .keepBoth)
        FolderStyleSurvivesTests.expectStyled(mounts[1].appendingPathComponent("项目"))
    }
}
