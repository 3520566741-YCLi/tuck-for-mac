import Foundation
import Testing
@testable import DesktopFramesCore

@Suite("自定义文件夹：颜色标签 / 符号表情 / 起名")
struct FolderStyleTests {
    let names = ["无", "灰色", "绿色", "紫色", "蓝色", "黄色", "红色", "橙色"]

    @Test("换颜色：去掉旧颜色标签，新颜色放最后，别的标签保留顺序")
    func replaceColor() {
        let tags = ["工作", "红色", "重要", "绿色"]
        #expect(FolderStyle.settingColor(4, in: tags, colorNames: names) == ["工作", "重要", "蓝色"])
        #expect(FolderStyle.settingColor(nil, in: tags, colorNames: names) == ["工作", "重要"])
        #expect(FolderStyle.settingColor(6, in: [], colorNames: names) == ["红色"])
        // 越界 / 0 = 无颜色，不会写进奇怪的标签
        #expect(FolderStyle.settingColor(0, in: ["红色"], colorNames: names) == [])
        #expect(FolderStyle.settingColor(99, in: ["工作"], colorNames: names) == ["工作"])
    }

    @Test("文件夹颜色 = 最后一个颜色标签（访达同款）")
    func lastColorWins() {
        #expect(FolderStyle.folderColor(of: ["红色", "绿色"], colorNames: names) == 2)
        #expect(FolderStyle.folderColor(of: ["绿色", "工作", "红色"], colorNames: names) == 6)
        #expect(FolderStyle.folderColor(of: ["工作"], colorNames: names) == nil)
        #expect(FolderStyle.folderColor(of: ["无"], colorNames: names) == nil)
    }

    @Test("符号 / 表情的存储格式和访达一致，并能读回")
    func glyphRoundTrip() throws {
        let sym = FolderStyle.Glyph.symbol("house.fill")
        #expect(String(decoding: sym.data, as: UTF8.self) == #"{"sym":"house.fill"}"#)
        #expect(FolderStyle.Glyph(data: sym.data) == sym)
        let emoji = FolderStyle.Glyph.emoji("🏠")
        #expect(FolderStyle.Glyph(data: emoji.data) == emoji)
        #expect(FolderStyle.Glyph(data: Data(#"{"emoji":"🏠"}"#.utf8)) == emoji)
        // 看不懂的内容不认
        #expect(FolderStyle.Glyph(data: Data("garbage".utf8)) == nil)
        #expect(FolderStyle.Glyph(data: Data(#"{"sym":""}"#.utf8)) == nil)
    }

    @Test("FinderInfo 自定义图标标志：只动第 8 字节那一位，其它字节不变")
    func customIconFlag() {
        var info = Data(repeating: 0, count: 32)
        info[9] = 0x80
        info[8] = 0x01
        let on = FolderStyle.settingCustomIconFlag(true, in: info)
        #expect(on[8] == 0x05 && on[9] == 0x80 && on.count == 32)
        let off = FolderStyle.settingCustomIconFlag(false, in: on)
        #expect(off == info)
        // 没有 FinderInfo：补齐 32 字节
        let fresh = FolderStyle.settingCustomIconFlag(true, in: nil)
        #expect(fresh.count == 32 && fresh[8] == 0x04)
        #expect(FolderStyle.isEmptyFinderInfo(FolderStyle.settingCustomIconFlag(false, in: fresh)))
    }

    @Test("导入的文件起名不和已有文件重名（不区分大小写）")
    func uniqueNames() {
        #expect(FolderStyle.uniqueName(base: "照片", ext: "jpeg", existing: []) == "照片.jpeg")
        #expect(FolderStyle.uniqueName(base: "照片", ext: "jpeg", existing: ["照片.jpeg"]) == "照片 2.jpeg")
        #expect(FolderStyle.uniqueName(base: "Scan", ext: "pdf", existing: ["scan.PDF", "Scan 2.pdf"]) == "Scan 3.pdf")
        #expect(FolderStyle.uniqueName(base: "Notes", ext: "", existing: ["Notes"]) == "Notes 2")
    }
}
