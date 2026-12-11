import Foundation

/// 访达「自定义文件夹」（macOS 26 起）用到的纯逻辑：颜色标签合并、符号 / 表情的存储格式、FinderInfo 标志、导入文件起名。
/// 真正读写文件属性在 App 层，这里只做不碰磁盘的部分，方便测试。
public enum FolderStyle {
    /// 访达把文件夹上的符号 / 表情记在这个扩展属性里，内容是一小段 JSON：{"sym":"house.fill"} 或 {"emoji":"🏠"}。
    public static let glyphAttribute = "com.apple.icon.folder#S"
    /// FinderInfo 第 8 字节的 0x04 = kHasCustomIcon；只放了符号 / 表情的文件夹要有它，访达才会画。
    public static let customIconByte = 8
    public static let customIconBit: UInt8 = 0x04

    /// 文件夹上的符号或表情。
    public enum Glyph: Equatable, Sendable {
        case symbol(String)
        case emoji(String)

        /// 写进扩展属性的内容（和访达自己写的一样）。
        public var data: Data {
            let object: [String: String]
            switch self {
            case .symbol(let name): object = ["sym": name]
            case .emoji(let text): object = ["emoji": text]
            }
            return (try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])) ?? Data()
        }

        /// 从扩展属性读回；看不懂的内容返回 nil（不去动它）。
        public init?(data: Data) {
            guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
            if let name = object["sym"] as? String, !name.isEmpty {
                self = .symbol(name)
            } else if let text = object["emoji"] as? String, !text.isEmpty {
                self = .emoji(text)
            } else {
                return nil
            }
        }
    }

    /// 换文件夹颜色：去掉已有的颜色标签（7 个系统颜色的名字），再把新颜色放在最后（访达按最后一个颜色标签上色）。
    /// 别的标签（用户自己起名的）原样保留、顺序不变。`color` 为 nil = 无颜色。
    /// - Parameters:
    ///   - colorNames: 系统颜色标签名，下标就是标签序号（`NSWorkspace.fileLabels`，0 = 无）。
    public static func settingColor(_ color: Int?, in tags: [String], colorNames: [String]) -> [String] {
        let colorSet = Set(colorNames.dropFirst())
        var result = tags.filter { !colorSet.contains($0) }
        if let color, colorNames.indices.contains(color), color > 0 {
            result.append(colorNames[color])
        }
        return result
    }

    /// 标签里决定文件夹颜色的那个序号（最后一个颜色标签；没有 = nil）。和访达一致。
    public static func folderColor(of tags: [String], colorNames: [String]) -> Int? {
        var found: Int?
        for tag in tags {
            if let index = colorNames.firstIndex(of: tag), index > 0 { found = index }
        }
        return found
    }

    /// 打开 / 关掉 FinderInfo 里的「有自定义图标」标志。数据不足 32 字节时补齐。
    public static func settingCustomIconFlag(_ on: Bool, in info: Data?) -> Data {
        var bytes = [UInt8](info ?? Data())
        if bytes.count < 32 { bytes += [UInt8](repeating: 0, count: 32 - bytes.count) }
        if on {
            bytes[customIconByte] |= customIconBit
        } else {
            bytes[customIconByte] &= ~customIconBit
        }
        return Data(bytes)
    }

    /// FinderInfo 是否全是 0（全 0 时删掉整个属性，和访达一样不留空壳）。
    public static func isEmptyFinderInfo(_ info: Data) -> Bool {
        info.allSatisfy { $0 == 0 }
    }

    /// 不和已有文件重名的名字：「名字.jpeg」→「名字 2.jpeg」→「名字 3.jpeg」…（访达同款）。
    public static func uniqueName(base: String, ext: String, existing: Set<String>) -> String {
        let suffix = ext.isEmpty ? "" : ".\(ext)"
        let lowered = Set(existing.map { $0.lowercased() })
        var candidate = base + suffix
        var n = 2
        while lowered.contains(candidate.lowercased()) {
            candidate = "\(base) \(n)\(suffix)"
            n += 1
        }
        return candidate
    }
}
