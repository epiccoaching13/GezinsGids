import Foundation
import SwiftData

/// Een gezinslid in de GezinsGids, vormgegeven als een eigen 'omroepkanaal'
/// met een VPRO 80s/90s-kleur en Nano Banana-portret.
@Model
final class FamilyMember {
    var id: UUID = UUID()
    var name: String = ""
    var role: String = ""
    var channelCode: String = "KAN. 01"
    var colorHex: String = "#1A47B8"
    var avatarAssetName: String = "AvatarPapa"
    var motto: String = ""
    var sortOrder: Int = 0

    init(
        id: UUID = UUID(),
        name: String,
        role: String,
        channelCode: String,
        colorHex: String,
        avatarAssetName: String,
        motto: String = "",
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.channelCode = channelCode
        self.colorHex = colorHex
        self.avatarAssetName = avatarAssetName
        self.motto = motto
        self.sortOrder = sortOrder
    }

    /// Beschikbare VPRO 80s/90s-avatarillustraties (gegenereerd met Nano Banana).
    static let availableAvatars: [(asset: String, label: String)] = [
        ("AvatarPapa", "Bril & Snor"),
        ("AvatarMama", "Bob & Oorbellen"),
        ("AvatarSam", "Koptelefoon"),
        ("AvatarLotte", "Blauwe Bril")
    ]

    /// Beschikbare VPRO-zeefdrukkleuren voor gezinsleden.
    static let paletteHexOptions: [(hex: String, name: String)] = [
        ("#1A47B8", "Omroepblauw"),
        ("#F5C400", "Achterwerk Geel"),
        ("#009B8A", "Teletekst Groen"),
        ("#D91E78", "Drupsteen Magenta"),
        ("#E52D27", "VPRO Signaalrood"),
        ("#F26419", "Koper Oranje")
    ]
}
