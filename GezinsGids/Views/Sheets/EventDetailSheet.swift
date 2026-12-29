import SwiftData
import SwiftUI

/// Uitgebreide VPRO Gids-programmapagina voor een geselecteerde afspraak.
struct EventDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FamilyMember.sortOrder) private var allMembers: [FamilyMember]

    let event: CalendarEvent
    let onEdit: () -> Void

    @State private var exportMessage: String?
    @State private var showDeleteConfirm = false

    private var assignedMembers: [FamilyMember] {
        let ids = Set(event.memberIDs)
        guard !ids.isEmpty else { return allMembers }
        return allMembers.filter { ids.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                VPROPaperBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Eventuele Nano Banana-rubrieksvignet
                        if let vignette = event.category.vignetteAssetName {
                            Image(vignette)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 185)
                                .frame(maxWidth: .infinity)
                                .background(VPROColor.paper)
                                .clipped()
                                .vproCard(fill: VPROColor.paper, shadowOffset: 4)
                        }

                        // Kop + stempels
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                VPROStampBadge(
                                    text: event.category.rawValue,
                                    background: Color(hex: event.category.accentHex),
                                    foreground: VPROColor.contrastingInk(forHex: event.category.accentHex),
                                    rotation: -1.5
                                )
                                if event.isHighlighted {
                                    VPROStampBadge(text: "UITGELICHT!", background: VPROColor.red, foreground: VPROColor.creamInk, rotation: 2)
                                }
                                if event.isWholeFamily {
                                    VPROStampBadge(text: "HELE GEZIN", background: VPROColor.yellow, foreground: VPROColor.darkInk, rotation: -1)
                                }
                            }

                            Text(event.title)
                                .font(VPROFont.masthead(30))
                                .foregroundStyle(VPROColor.ink)
                                .strikethrough(event.isCompleted, color: VPROColor.red)

                            VPROTestCardBar(height: 6)
                        }

                        // Tijd, locatie, herhaling
                        VStack(alignment: .leading, spacing: 10) {
                            detailRow(
                                icon: "clock.fill",
                                label: "UITZENDTIJD",
                                value: event.isAllDay
                                    ? "\(DutchDateFormatter.fullDayHeader.string(from: event.startDate).capitalized) — Hele dag"
                                    : "\(DutchDateFormatter.fullDayHeader.string(from: event.startDate).capitalized) • \(DutchDateFormatter.timeOnly.string(from: event.startDate)) – \(DutchDateFormatter.timeOnly.string(from: event.endDate))"
                            )

                            if !event.location.isEmpty {
                                detailRow(icon: "mappin.and.ellipse", label: "LOCATIE", value: event.location)
                            }

                            if event.recurrence != .none {
                                detailRow(icon: "repeat", label: "HERHALING", value: event.recurrence.rawValue)
                            }

                            if !event.notes.isEmpty {
                                VPROZigZagDivider(color: VPROColor.ink.opacity(0.35))
                                Text("REDACTIENOTITIES")
                                    .font(VPROFont.mono(10.5, weight: .black))
                                    .foregroundStyle(VPROColor.red)
                                Text(event.notes)
                                    .font(VPROFont.body(15))
                                    .foregroundStyle(VPROColor.ink)
                            }
                        }
                        .padding(14)
                        .vproCard(fill: VPROColor.card, shadowOffset: 4)

                        // Deelnemende gezinsleden
                        VStack(alignment: .leading, spacing: 10) {
                            Text(event.isWholeFamily ? "HELE GEZIN DOET MEE" : "BETROKKEN KANALEN")
                                .font(VPROFont.mono(11, weight: .black))
                                .foregroundStyle(VPROColor.ink)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(assignedMembers) { member in
                                        HStack(spacing: 8) {
                                            MemberAvatarBadge(member: member, size: 38, showShadow: false)
                                            VStack(alignment: .leading, spacing: 1) {
                                                Text(member.name)
                                                    .font(VPROFont.headline(15))
                                                    .foregroundStyle(VPROColor.ink)
                                                Text(member.channelCode)
                                                    .font(VPROFont.mono(9.5, weight: .bold))
                                                    .foregroundStyle(Color(hex: member.colorHex))
                                            }
                                        }
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 6)
                                        .vproCard(fill: VPROColor.paper, shadowOffset: 2.5)
                                    }
                                }
                            }
                        }

                        // Acties
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                Button {
                                    VPROHaptics.success()
                                    event.isCompleted.toggle()
                                    try? modelContext.save()
                                } label: {
                                    Label(
                                        event.isCompleted ? "HEROPENEN" : "AFVINKEN",
                                        systemImage: event.isCompleted ? "arrow.uturn.backward" : "checkmark"
                                    )
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(
                                    VPROButtonStyle(
                                        fill: event.isCompleted ? VPROColor.yellow : VPROColor.teal,
                                        foreground: event.isCompleted ? VPROColor.darkInk : VPROColor.creamInk
                                    )
                                )

                                Button {
                                    VPROHaptics.tap()
                                    dismiss()
                                    onEdit()
                                } label: {
                                    Label("BEWERK", systemImage: "pencil")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(VPROButtonStyle(fill: VPROColor.blue, foreground: VPROColor.creamInk))
                            }

                            Button {
                                Task {
                                    _ = await EventKitService.shared.exportToAppleCalendar(event)
                                    exportMessage = EventKitService.shared.lastStatusMessage
                                }
                            } label: {
                                Label("ZET IN APPLE AGENDA", systemImage: "calendar.badge.plus")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(VPROButtonStyle(fill: VPROColor.yellow, foreground: VPROColor.darkInk))

                            if let exportMessage {
                                Text(exportMessage)
                                    .font(VPROFont.mono(11, weight: .bold))
                                    .foregroundStyle(VPROColor.teal)
                            }

                            Button(role: .destructive) {
                                showDeleteConfirm = true
                            } label: {
                                Text("VERWIJDER UIT SPOORBOEKJE")
                                    .font(VPROFont.mono(11.5, weight: .black))
                                    .foregroundStyle(VPROColor.red)
                                    .padding(.top, 6)
                            }
                        }
                    }
                    .padding(18)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Sluiten") { dismiss() }
                }
            }
            .confirmationDialog(
                "Afspraak verwijderen?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Verwijderen", role: .destructive) {
                    NotificationService.shared.cancelReminder(for: event.id)
                    modelContext.delete(event)
                    try? modelContext.save()
                    dismiss()
                }
                Button("Annuleer", role: .cancel) {}
            }
        }
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .black))
                .foregroundStyle(VPROColor.red)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(VPROFont.mono(10, weight: .black))
                    .foregroundStyle(VPROColor.ink.opacity(0.65))
                Text(value)
                    .font(VPROFont.body(15, weight: .semibold))
                    .foregroundStyle(VPROColor.ink)
            }
        }
    }
}
