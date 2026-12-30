import Foundation
import Testing
@testable import DesktopFramesCore

/// 替身 / 符号链接指向哪个文件夹：分区里替身的图标要画成被指向的文件夹（不是空白文稿）。
@Suite("替身指向的文件夹")
struct AliasTargetTests {

    private func sandbox() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("AliasTargetTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    private func makeAlias(to target: URL, at dest: URL) throws {
        let data = try target.bookmarkData(options: .suitableForBookmarkFile, includingResourceValuesForKeys: nil, relativeTo: nil)
        try URL.writeBookmarkData(data, to: dest)
    }

    private func same(_ a: URL?, _ b: URL) -> Bool {
        a?.resolvingSymlinksInPath().standardizedFileURL.path == b.resolvingSymlinksInPath().standardizedFileURL.path
    }

    @Test("中文名文件夹的替身 → 指向那个文件夹")
    func chineseFolderAlias() throws {
        let root = try sandbox()
        defer { try? FileManager.default.removeItem(at: root) }
        let folder = root.appendingPathComponent("当前工作文件夹 🗂", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let alias = root.appendingPathComponent("当前工作文件夹")
        try makeAlias(to: folder, at: alias)
        #expect(FileTypeInspector.kind(of: alias) == .file)
        #expect(same(FileTypeInspector.aliasFolderTarget(of: alias), folder))
    }

    @Test("符号链接指向文件夹 → 指向那个文件夹")
    func symlinkFolder() throws {
        let root = try sandbox()
        defer { try? FileManager.default.removeItem(at: root) }
        let folder = root.appendingPathComponent("资料", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let link = root.appendingPathComponent("资料 链接")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: folder)
        #expect(same(FileTypeInspector.aliasFolderTarget(of: link), folder))
    }

    @Test("指向文件、应用、断了的替身、普通文件夹 → nil（交给系统图标）")
    func notFolderTargets() throws {
        let root = try sandbox()
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("报告.txt")
        try "x".write(to: file, atomically: true, encoding: .utf8)
        let fileAlias = root.appendingPathComponent("报告 的替身")
        try makeAlias(to: file, at: fileAlias)
        #expect(FileTypeInspector.aliasFolderTarget(of: fileAlias) == nil)
        #expect(same(FileTypeInspector.aliasTarget(of: fileAlias), file))

        let app = root.appendingPathComponent("演示.app", isDirectory: true)
        try FileManager.default.createDirectory(at: app.appendingPathComponent("Contents"), withIntermediateDirectories: true)
        let appAlias = root.appendingPathComponent("演示 的替身")
        try makeAlias(to: app, at: appAlias)
        #expect(FileTypeInspector.aliasFolderTarget(of: appAlias) == nil)
        #expect(same(FileTypeInspector.aliasTarget(of: appAlias), app))

        let gone = root.appendingPathComponent("会被删掉", isDirectory: true)
        try FileManager.default.createDirectory(at: gone, withIntermediateDirectories: true)
        let broken = root.appendingPathComponent("断链 的替身")
        try makeAlias(to: gone, at: broken)
        try FileManager.default.removeItem(at: gone)
        #expect(FileTypeInspector.aliasFolderTarget(of: broken) == nil)
        #expect(FileTypeInspector.aliasTarget(of: broken) == nil)

        #expect(FileTypeInspector.aliasFolderTarget(of: root) == nil)
        #expect(FileTypeInspector.aliasFolderTarget(of: file) == nil)
        #expect(FileTypeInspector.aliasTarget(of: file) == nil)
    }
}
