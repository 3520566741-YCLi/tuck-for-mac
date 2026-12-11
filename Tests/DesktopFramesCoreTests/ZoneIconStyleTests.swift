import Foundation
import Testing
@testable import DesktopFramesCore

@Suite("分区图标大小 / 字号")
struct ZoneIconStyleTests {

    @Test("旧存档没有这几项：读出来是 nil，实际用默认 44pt / 11pt")
    func oldLayoutDefaults() throws {
        let json = #"{"tint":"white","opacity":0.9,"collapsed":false}"#
        let a = try JSONDecoder().decode(ZoneAppearance.self, from: Data(json.utf8))
        #expect(a.iconSize == nil && a.labelSize == nil)
        #expect(a.resolvedIconSize == 44)
        #expect(a.resolvedLabelSize == 11)
    }

    @Test("超范围 / 非数字的值收回合法范围")
    func clamps() {
        #expect(ZoneIconStyle.clampIcon(500) == ZoneIconStyle.iconRange.upperBound)
        #expect(ZoneIconStyle.clampIcon(3) == ZoneIconStyle.iconRange.lowerBound)
        #expect(ZoneIconStyle.clampIcon(.nan) == ZoneIconStyle.defaultIconSize)
        #expect(ZoneIconStyle.clampLabel(100) == ZoneIconStyle.labelRange.upperBound)
        #expect(ZoneIconStyle.clampLabel(-.infinity) == ZoneIconStyle.defaultLabelSize)
        // 被改坏的存档也不会画出巨大的图标
        let a = ZoneAppearance(iconSize: 9999, labelSize: 0)
        #expect(a.resolvedIconSize == ZoneIconStyle.iconRange.upperBound)
        #expect(a.resolvedLabelSize == ZoneIconStyle.labelRange.lowerBound)
    }

    @Test("存读往返；没设的项不写进文件（旧版本 Tuck 读得懂）")
    func roundTrip() throws {
        let a = ZoneAppearance(iconSize: 64)
        let data = try JSONEncoder().encode(a)
        let text = String(decoding: data, as: UTF8.self)
        #expect(!text.contains("labelSize"))
        #expect(try JSONDecoder().decode(ZoneAppearance.self, from: data) == a)
    }

    @Test("AppModel：只改那一个分区、能恢复默认、能套用到全部，并落盘")
    @MainActor
    func setResetApplyAll() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("IconStyle-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = ZoneStore(layoutFile: root.appendingPathComponent("layout.json"), backupsDirectory: root.appendingPathComponent("Backups"))
        let model = AppModel(store: store, screens: [])
        let z1 = model.createZone(kind: .virtual, name: "一", frame: ZoneFrame(), screenID: "1", backingFolderPath: nil)
        let z2 = model.createZone(kind: .folder, name: "二", frame: ZoneFrame(x: 500), screenID: "1", backingFolderPath: nil)
        model.setTint(zoneID: z2.id, tint: "classicBlue20")

        model.setIconSize(zoneID: z1.id, size: 66.4)
        model.setLabelSize(zoneID: z1.id, size: 13)
        #expect(model.zone(id: z1.id)?.appearance.iconSize == 66)
        #expect(model.zone(id: z1.id)?.appearance.labelSize == 13)
        #expect(model.zone(id: z2.id)?.appearance.iconSize == nil)

        model.applyIconStyleToAll(from: z1.id)
        let a2 = try #require(model.zone(id: z2.id)?.appearance)
        #expect(a2.iconSize == 66 && a2.labelSize == 13)
        #expect(a2.tint == "classicBlue20") // 别的外观不动

        model.setIconSize(zoneID: z1.id, size: nil)
        #expect(model.zone(id: z1.id)?.appearance.iconSize == nil)

        model.persistNow()
        let saved = store.load().document
        #expect(saved.zones.first { $0.id == z2.id }?.appearance.labelSize == 13)
        #expect(saved.zones.first { $0.id == z1.id }?.appearance.iconSize == nil)
    }
}
