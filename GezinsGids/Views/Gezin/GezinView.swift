import SwiftData
import SwiftUI

/// Hoofdscherm 4: De 'Redactie' — gezinsleden beheren, thema (Gids Papier / Teletekst Nacht),
/// Apple Agenda-sync, meldingen en Nano Banana-colofon.
struct GezinView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FamilyMember.sortOrder) private var members: [FamilyMember]
    @Query private var events: [CalendarEvent]

    @AppStorage("vproAppearanceMode") private var appearanceRaw: String = VPROAppearanceMode.paper.rawValue
    @StateObject private var eventKit = EventKitService.shared
    @StateObject private var notifications = NotificationService.shared

    @State private var showAddMember = false
    @State private var newName = ""
    @State private var newRole = ""
    @State private var newMotto = ""
    @State private var newAvatar = "AvatarPapa"
    @State private var newColorHex = "#1A47B8"
    @State private var syncFeedback: String?

    var body: some View {
        ZStack {
            VPROPaperBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    familyMembersSection
                    appearanceSection
                    integrationsSection
                    nanoBananaColofonSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 104)
            }
        }
        .sheet(isPresented: $showAddMember) {
            addMemberSheet
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("REDACTIE")
                        .font(VPROFont.masthead(34))
                        .foregroundStyle(VPROColor.ink)
                    Text("GEZINSLEDEN, STIJL & IPHONE-KOPPELINGEN")
                        .font(VPROFont.mono(10.5, weight: .bold))
                        .foregroundStyle(VPROColor.ink.opacity(0.7))
                }
                Spacer()
                Button {
                    VPROHaptics.stamp()
                    showAddMember = true
                } label: {
                    Label("LID", systemImage: "person.badge.plus")
                }
                .buttonStyle(VPROButtonStyle(fill: VPROColor.blue, foreground: VPROColor.creamInk))
            }
            VPROTestCardBar(height: 6)
        }
    }

    // MARK: - Family Channels

    private var familyMembersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ONZE KANALEN (\(members.count))")
                .font(VPROFont.masthead(20))
                .foregroundStyle(VPROColor.ink)

            ForEach(members) { member in
                HStack(spacing: 12) {
                    MemberAvatarBadge(member: member, size: 62, showShadow: true)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(member.channelCode)
                                .font(VPROFont.mono(10, weight: .black))
                                .foregroundStyle(VPROColor.contrastingInk(forHex: member.colorHex))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: member.colorHex))
                                .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.4))

                            Text(member.role.uppercased())
                                .font(VPROFont.mono(10.5, weight: .bold))
                                .foregroundStyle(VPROColor.ink.opacity(0.7))
                        }

                        Text(member.name)
                            .font(VPROFont.masthead(22))
                            .foregroundStyle(VPROColor.ink)

                        if !member.motto.isEmpty {
                            Text(member.motto)
                                .font(VPROFont.body(13))
                                .foregroundStyle(VPROColor.ink.opacity(0.75))
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    if members.count > 1 {
                        Button {
                            VPROHaptics.tap()
                            modelContext.delete(member)
                            try? modelContext.save()
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(VPROColor.red)
                                .padding(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(11)
                .vproCard(fill: VPROColor.card, shadowOffset: 4)
            }
        }
    }

    // MARK: - Appearance Toggle (Gids Papier vs Teletekst Nacht)

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("DRUKWERK & BEELDSCHERM")
                .font(VPROFont.masthead(20))
                .foregroundStyle(VPROColor.ink)

            HStack(spacing: 8) {
                ForEach(VPROAppearanceMode.allCases) { mode in
                    let active = appearanceRaw == mode.rawValue
                    Button {
                        VPROHaptics.stamp()
                        appearanceRaw = mode.rawValue
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: icon(for: mode))
                                .font(.system(size: 18, weight: .black))
                            Text(mode.rawValue.uppercased())
                                .font(VPROFont.mono(10, weight: .black))
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(active ? VPROColor.creamInk : VPROColor.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(active ? VPROColor.red : VPROColor.card)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    // MARK: - Native iPhone Integrations

    private var integrationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("IPHONE-KOPPELINGEN")
                .font(VPROFont.masthead(20))
                .foregroundStyle(VPROColor.ink)

            // Apple Agenda (EventKit)
            HStack(spacing: 12) {
                Image(systemName: "calendar.badge.plus")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(VPROColor.creamInk)
                    .frame(width: 44, height: 44)
                    .background(VPROColor.blue)
                    .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Apple Agenda (EventKit)")
                        .font(VPROFont.headline(16))
                        .foregroundStyle(VPROColor.ink)
                    Text("Exporteer alle gezinsafspraken naar je iPhone Agenda.")
                        .font(VPROFont.body(12.5))
                        .foregroundStyle(VPROColor.ink.opacity(0.75))
                }

                Spacer()

                Button("SYNC") {
                    Task {
                        var exported = 0
                        for ev in events {
                            if await eventKit.exportToAppleCalendar(ev) {
                                exported += 1
                            }
                        }
                        syncFeedback = exported > 0
                            ? "\(exported) afspraken gesynchroniseerd met Apple Agenda!"
                            : (eventKit.lastStatusMessage ?? "Geen toegang tot Apple Agenda.")
                    }
                }
                .buttonStyle(VPROButtonStyle(fill: VPROColor.yellow, foreground: VPROColor.darkInk))
            }

            if let msg = syncFeedback {
                Text(msg)
                    .font(VPROFont.mono(11, weight: .bold))
                    .foregroundStyle(VPROColor.teal)
            }

            VPROZigZagDivider(color: VPROColor.ink.opacity(0.4))

            // Local Notifications
            HStack(spacing: 12) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(VPROColor.creamInk)
                    .frame(width: 44, height: 44)
                    .background(VPROColor.teal)
                    .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Programma-meldingen")
                        .font(VPROFont.headline(16))
                        .foregroundStyle(VPROColor.ink)
                    Text(
                        notifications.isAuthorized
                            ? "Meldingen staan aan — je krijgt op tijd een seintje."
                            : "Ontvang 30 minuten voor een afspraak een seintje."
                    )
                    .font(VPROFont.body(12.5))
                    .foregroundStyle(VPROColor.ink.opacity(0.75))
                }

                Spacer()

                Button(notifications.isAuthorized ? "AAN" : "AANZETTEN") {
                    Task {
                        let ok = await notifications.requestPermission()
                        if ok {
                            for ev in events {
                                await notifications.scheduleReminder(for: ev)
                            }
                        }
                    }
                }
                .buttonStyle(
                    VPROButtonStyle(
                        fill: notifications.isAuthorized ? VPROColor.teal : VPROColor.red,
                        foreground: VPROColor.creamInk
                    )
                )
            }
        }
        .padding(12)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    // MARK: - Nano Banana Artwork Colofon

    private var nanoBananaColofonSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("COLOFON • VPRO 80s/90s ASSETS")
                    .font(VPROFont.masthead(19))
                    .foregroundStyle(VPROColor.ink)
                Spacer()
                VPROStampBadge(
                    text: "NANO BANANA",
                    background: VPROColor.yellow,
                    foreground: VPROColor.darkInk,
                    rotation: 2
                )
            }

            Text("Alle illustraties en vignetten zijn ontworpen in de jaren 80/90 VPRO Gids- en Villa Achterwerk-zeefdrukstijl.")
                .font(VPROFont.body(13))
                .foregroundStyle(VPROColor.ink.opacity(0.8))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    colofonTile(asset: "VignetteKoken", caption: "ETEN & KOKEN")
                    colofonTile(asset: "VignetteSport", caption: "HANDBAL & FITNESS")
                    colofonTile(asset: "VignetteFeest", caption: "FEEST & UITJES")
                    colofonTile(asset: "VignetteRustdag", caption: "RUSTDAG")
                }
            }
        }
        .padding(12)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    private func colofonTile(asset: String, caption: String) -> some View {
        VStack(spacing: 5) {
            Image(asset)
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(VPROColor.ink, lineWidth: 2))
            Text(caption)
                .font(VPROFont.mono(9.5, weight: .black))
                .foregroundStyle(VPROColor.ink)
        }
    }

    // MARK: - Add Family Member Sheet

    private var addMemberSheet: some View {
        NavigationStack {
            ZStack {
                VPROPaperBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("NIEUW GEZINSLID")
                            .font(VPROFont.masthead(24))

                        VStack(alignment: .leading, spacing: 6) {
                            Text("NAAM")
                                .font(VPROFont.mono(11, weight: .black))
                            TextField("Bijv. Oma Riet", text: $newName)
                                .padding(10)
                                .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("ROL")
                                .font(VPROFont.mono(11, weight: .black))
                            TextField("Bijv. Oma / Oppas / Tiener", text: $newRole)
                                .padding(10)
                                .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("MOTTO")
                                .font(VPROFont.mono(11, weight: .black))
                            TextField("Bijv. Elke woensdag pannenkoeken", text: $newMotto)
                                .padding(10)
                                .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("KIES NANO BANANA-PORTRET")
                                .font(VPROFont.mono(11, weight: .black))
                            HStack(spacing: 10) {
                                ForEach(FamilyMember.availableAvatars, id: \.asset) { option in
                                    let active = newAvatar == option.asset
                                    Button {
                                        VPROHaptics.tap()
                                        newAvatar = option.asset
                                    } label: {
                                        Image(option.asset)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 64, height: 64)
                                            .clipShape(RoundedRectangle(cornerRadius: 4))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .stroke(active ? VPROColor.red : VPROColor.ink, lineWidth: active ? 3.5 : 1.8)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("KANAALKLEUR")
                                .font(VPROFont.mono(11, weight: .black))
                            HStack(spacing: 10) {
                                ForEach(FamilyMember.paletteHexOptions, id: \.hex) { option in
                                    let active = newColorHex == option.hex
                                    Button {
                                        VPROHaptics.tap()
                                        newColorHex = option.hex
                                    } label: {
                                        Circle()
                                            .fill(Color(hex: option.hex))
                                            .frame(width: 34, height: 34)
                                            .overlay(
                                                Circle().stroke(VPROColor.ink, lineWidth: active ? 3.5 : 1.5)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Button {
                            let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            let nextNum = members.count + 1
                            let member = FamilyMember(
                                name: trimmed,
                                role: newRole.isEmpty ? "Gezinslid" : newRole,
                                channelCode: String(format: "KAN. %02d", nextNum),
                                colorHex: newColorHex,
                                avatarAssetName: newAvatar,
                                motto: newMotto,
                                sortOrder: nextNum
                            )
                            modelContext.insert(member)
                            try? modelContext.save()
                            newName = ""
                            newRole = ""
                            newMotto = ""
                            VPROHaptics.success()
                            showAddMember = false
                        } label: {
                            Text("KANAAL TOEVOEGEN")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(VPROButtonStyle(fill: VPROColor.red, foreground: VPROColor.creamInk))
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding(18)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Sluiten") { showAddMember = false }
                }
            }
        }
    }

    private func icon(for mode: VPROAppearanceMode) -> String {
        switch mode {
        case .paper: return "newspaper.fill"
        case .teletekst: return "tv.fill"
        case .system: return "iphone"
        }
    }
}
