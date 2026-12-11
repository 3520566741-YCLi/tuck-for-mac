import Foundation

/// 分区类型。
///
/// - `folder`: 文件分区，关联一个真实文件夹（backingFolderPath）。拖入的新项目默认执行真实移动。
/// - `virtual`: 虚拟分区，只保存项目入口 URL，拖入绝不更改源文件路径。
/// - `app`: 应用分区，保存常用 App 的入口，不复制或移动 App。
///
/// 与 `docs/…/2026-09-05-desktop-organizer-design.md` 的 JSON `kind` 取值保持一致。
public enum ZoneKind: String, Codable, Sendable, CaseIterable {
    case folder
    case virtual
    case app

    public var displayName: String {
        switch self {
        case .folder: return L("文件分区", "Folder zone")
        case .virtual: return L("虚拟分区", "Regular zone")
        case .app: return L("应用分区", "App zone")
        }
    }

    /// 是否默认执行真实文件移动（仅 folder 分区）。
    public var movesFilesByDefault: Bool { self == .folder }
}

/// 分区内容显示方式。
public enum ZoneViewMode: String, Codable, Sendable, CaseIterable {
    case list
    case icon

    public var displayName: String {
        switch self {
        case .list: return L("列表", "List")
        case .icon: return L("图标", "Icons")
        }
    }
}

/// 分区内单个项目的类型。
public enum ZoneItemKind: String, Codable, Sendable, CaseIterable {
    case file
    case folder
    case application
}

/// 分区在屏幕上的位置与尺寸（AppKit 全局坐标，原点在主屏左下角，y 向上）。
public struct ZoneFrame: Codable, Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double = 0, y: Double = 0, width: Double = 420, height: Double = 300) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

/// 分区外观（首版只落库，UI 逐项应用）。
public struct ZoneAppearance: Codable, Equatable, Sendable {
    public var tint: String
    public var opacity: Double
    public var collapsed: Bool
    /// 这个分区自己的玻璃质感 / 边缘光效 / 折射（存原始字符串，取值见 App 层的 GlassStyle / GlassEdge / GlassRefraction）。
    /// nil = 跟随菜单栏里的默认值（默认值改了，没单独设过的分区一起变）。旧存档没有这几项，读出来就是 nil。
    public var glassStyle: String?
    public var glassEdge: String?
    public var glassRefraction: String?
    /// 图标视图里图标的边长（pt）。nil = 默认 44（旧存档没有这项）。取值范围见 `ZoneIconStyle`。
    public var iconSize: Double?
    /// 图标 / 列表里文件名的字号（pt）。nil = 默认（图标视图 11、列表 12）。
    public var labelSize: Double?

    public init(tint: String = "white", opacity: Double = 0.9, collapsed: Bool = false,
                glassStyle: String? = nil, glassEdge: String? = nil, glassRefraction: String? = nil,
                iconSize: Double? = nil, labelSize: Double? = nil) {
        self.tint = tint
        self.opacity = opacity
        self.collapsed = collapsed
        self.glassStyle = glassStyle
        self.glassEdge = glassEdge
        self.glassRefraction = glassRefraction
        self.iconSize = iconSize
        self.labelSize = labelSize
    }

    /// 实际使用的图标边长（nil / 超范围都收回到合法值）。
    public var resolvedIconSize: Double { ZoneIconStyle.clampIcon(iconSize ?? ZoneIconStyle.defaultIconSize) }
    /// 实际使用的文件名字号（图标视图）。
    public var resolvedLabelSize: Double { ZoneIconStyle.clampLabel(labelSize ?? ZoneIconStyle.defaultLabelSize) }
}

/// 分区里图标 / 文字大小的取值范围和默认值（图标视图）。
public enum ZoneIconStyle {
    public static let defaultIconSize: Double = 44
    public static let iconRange: ClosedRange<Double> = 28...96
    public static let defaultLabelSize: Double = 11
    public static let labelRange: ClosedRange<Double> = 9...16

    public static func clampIcon(_ v: Double) -> Double {
        guard v.isFinite else { return defaultIconSize }
        return min(max(v.rounded(), iconRange.lowerBound), iconRange.upperBound)
    }

    public static func clampLabel(_ v: Double) -> Double {
        guard v.isFinite else { return defaultLabelSize }
        return min(max((v * 2).rounded() / 2, labelRange.lowerBound), labelRange.upperBound)
    }
}

/// 分区内的项目入口。url 始终是绝对 file URL；folder 分区经真实移动后指向关联文件夹内的新位置，
/// virtual / app 分区始终指向源位置。
public struct ZoneItem: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var url: URL
    public var kind: ZoneItemKind
    /// 可选展示名；为空时由 App 层从文件名推导。
    public var displayName: String?
    /// 真实移动前的原始位置（folder 分区拖入时记录；退出“放回桌面原位置”据此还原）。
    /// 旧存档 / 虚拟 / 应用分区为 nil。
    public var movedFrom: URL?
    /// 真实移入文件分区时记录的文件编号（inode）。退出归位前核对，编号不符（已被换成别的文件）就不动。
    public var movedFileNumber: UInt64?

    public init(id: UUID = UUID(), url: URL, kind: ZoneItemKind, displayName: String? = nil, movedFrom: URL? = nil) {
        self.id = id
        self.url = url
        self.kind = kind
        self.displayName = displayName
        self.movedFrom = movedFrom
    }

    private enum CodingKeys: String, CodingKey {
        case id, url, kind, displayName, movedFrom, movedFileNumber
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        guard let urlString = try c.decodeIfPresent(String.self, forKey: .url) else {
            throw DecodingError.keyNotFound(
                CodingKeys.url,
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "item 缺少 url")
            )
        }
        // 只接受本地文件 URL：被篡改的布局里若写入 https:// 或自定义 scheme，
        // 双击时会被 NSWorkspace 当网页 / 外部 App 打开。
        guard let url = URL(string: urlString), url.isFileURL else {
            throw DecodingError.dataCorruptedError(
                forKey: CodingKeys.url,
                in: c,
                debugDescription: "不是本地文件 url: \(urlString)"
            )
        }
        self.url = url
        kind = try c.decodeIfPresent(ZoneItemKind.self, forKey: .kind) ?? .file
        displayName = try c.decodeIfPresent(String.self, forKey: .displayName)
        if let movedFromString = try c.decodeIfPresent(String.self, forKey: .movedFrom),
           let movedFromURL = URL(string: movedFromString), movedFromURL.isFileURL {
            self.movedFrom = movedFromURL
        }
        movedFileNumber = try? c.decodeIfPresent(UInt64.self, forKey: .movedFileNumber)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(url.absoluteString, forKey: .url)
        try c.encode(kind, forKey: .kind)
        try c.encodeIfPresent(displayName, forKey: .displayName)
        try c.encodeIfPresent(movedFrom?.absoluteString, forKey: .movedFrom)
        try c.encodeIfPresent(movedFileNumber, forKey: .movedFileNumber)
    }
}

/// 一个桌面分区。
public struct Zone: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    public var kind: ZoneKind
    public var frame: ZoneFrame
    /// 分区所在的显示器标识（App 层生成，如 CGDirectDisplayID 或显示器名）。
    public var screenID: String
    public var appearance: ZoneAppearance
    /// 标签页（阶段 B 使用，首版为空数组，仍按设计文档落库）。
    public var tabs: [String]
    /// 保留的安全书签字段：本应用当前非沙盒，实际以 backingFolderPath 为准；该字段为空。
    public var backingFolderBookmark: String?
    /// folder 分区关联的真实文件夹绝对路径。
    public var backingFolderPath: String?
    /// 是否锁定位置（锁定后窗口不可拖动/缩放）。
    public var locked: Bool
    /// 内容显示方式（列表 / 图标）。
    public var viewMode: ZoneViewMode
    /// 自动排序方式（只影响显示顺序；`manual` = 按 items 里保存的顺序）。
    public var sortOrder: ZoneSortOrder
    /// 反过来排（名称 Z→A、日期旧的在前、小的在前）。
    public var sortReversed: Bool
    public var items: [ZoneItem]
    /// 「下载分区」：文件分区里关联文件夹的内容**自动**出现在分区里（浏览器下载到这个文件夹就直接进分区）。
    /// 这些自动出现的入口不写进布局（每次启动从文件夹重新列出），只保存从别处拖进来、真实移动过的项目
    /// （带 movedFrom，退出归位要用）。这样旧版本 Tuck 读到这个布局，也不会把下载的文件“归位”到桌面上。
    public var liveFolder: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        kind: ZoneKind,
        frame: ZoneFrame = ZoneFrame(),
        screenID: String = "",
        appearance: ZoneAppearance = ZoneAppearance(),
        tabs: [String] = [],
        backingFolderBookmark: String? = nil,
        backingFolderPath: String? = nil,
        locked: Bool = false,
        viewMode: ZoneViewMode = .list,
        sortOrder: ZoneSortOrder = .manual,
        sortReversed: Bool = false,
        items: [ZoneItem] = [],
        liveFolder: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.frame = frame
        self.screenID = screenID
        self.appearance = appearance
        self.tabs = tabs
        self.backingFolderBookmark = backingFolderBookmark
        self.backingFolderPath = backingFolderPath
        self.locked = locked
        self.viewMode = viewMode
        self.sortOrder = sortOrder
        self.sortReversed = sortReversed
        self.items = items
        self.liveFolder = liveFolder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, kind, frame, screenID, appearance, tabs
        case backingFolderBookmark, backingFolderPath, locked, viewMode, sortOrder, sortReversed, items, liveFolder, createdAt, updatedAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? L("分区", "Zone")
        kind = try c.decodeIfPresent(ZoneKind.self, forKey: .kind) ?? .virtual
        frame = try c.decodeIfPresent(ZoneFrame.self, forKey: .frame) ?? ZoneFrame()
        screenID = try c.decodeIfPresent(String.self, forKey: .screenID) ?? ""
        appearance = try c.decodeIfPresent(ZoneAppearance.self, forKey: .appearance) ?? ZoneAppearance()
        tabs = try c.decodeIfPresent([String].self, forKey: .tabs) ?? []
        backingFolderBookmark = try c.decodeIfPresent(String.self, forKey: .backingFolderBookmark)
        backingFolderPath = try c.decodeIfPresent(String.self, forKey: .backingFolderPath)
        locked = try c.decodeIfPresent(Bool.self, forKey: .locked) ?? false
        viewMode = try c.decodeIfPresent(ZoneViewMode.self, forKey: .viewMode) ?? .list
        // 旧存档没有这两项 / 以后的版本写了不认识的排序方式：都当作手动排列，不让整个布局失败
        sortOrder = (try? c.decodeIfPresent(ZoneSortOrder.self, forKey: .sortOrder)) ?? .manual
        sortReversed = (try? c.decodeIfPresent(Bool.self, forKey: .sortReversed)) ?? false
        // 逐条容错：某一条损坏 / 不是本地文件 URL 时只丢掉这一条，不让整个布局被判为损坏。
        items = (try c.decodeIfPresent([LossyItem].self, forKey: .items) ?? []).compactMap(\.value)
        liveFolder = (try? c.decodeIfPresent(Bool.self, forKey: .liveFolder)) ?? false
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(kind, forKey: .kind)
        try c.encode(frame, forKey: .frame)
        try c.encode(screenID, forKey: .screenID)
        try c.encode(appearance, forKey: .appearance)
        try c.encode(tabs, forKey: .tabs)
        try c.encodeIfPresent(backingFolderBookmark, forKey: .backingFolderBookmark)
        try c.encodeIfPresent(backingFolderPath, forKey: .backingFolderPath)
        try c.encode(locked, forKey: .locked)
        try c.encode(viewMode, forKey: .viewMode)
        try c.encode(sortOrder, forKey: .sortOrder)
        try c.encode(sortReversed, forKey: .sortReversed)
        // 下载分区：自动列出的入口不落盘（见 liveFolder 的说明），只留真实移动进来的
        try c.encode(liveFolder ? items.filter { $0.movedFrom != nil } : items, forKey: .items)
        if liveFolder { try c.encode(true, forKey: .liveFolder) }
        try c.encode(createdAt, forKey: .createdAt)
        try c.encode(updatedAt, forKey: .updatedAt)
    }

    /// 是否在自动排序（自动排序时不能手动拖动调整顺序，和访达一样）。
    public var isAutoSorted: Bool { sortOrder != .manual }

    /// 是否为虚拟/应用等不改动源文件的分区。
    public var isEntryOnly: Bool { kind != .folder }

    /// folder 分区关联文件夹的 URL（非沙盒下由路径解析）。
    public var backingFolderURL: URL? {
        guard let path = backingFolderPath else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }
}

/// 解码单个条目失败时返回 nil，而不是让整个数组失败。
private struct LossyItem: Decodable {
    let value: ZoneItem?
    init(from decoder: Decoder) throws {
        value = try? ZoneItem(from: decoder)
    }
}
