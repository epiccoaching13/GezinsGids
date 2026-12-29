import SwiftData
import SwiftUI

/// Modale VPRO-editor om een nieuwe gezinsafspraak aan te maken of een bestaande te wijzigen.
struct EventEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FamilyMember.sortOrder) private var members: [FamilyMember]

    let existingEvent: CalendarEvent?
    let defaultDate: Date

    @State private var title: String = ""
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date().addingTimeInterval(3600)
    @State private var isAllDay: Bool = false
    @State private var location: String = ""
    @State private var notes: String = ""
    @State private var category: EventCategory = .gezin
    @State private var recurrence: RecurrenceRule = .none
    @State private var selectedMemberIDs: Set<UUID> = []
    @State private var isHighlighted: Bool = false
    @State private var reminderMinutes: Int = 30

    private let reminderOptions: [(minutes: Int, label: String)] = [
        (0, "Uit"),
        (15, "15 min"),
        (30, "30 min"),
        (60, "1 uur")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                VPROPaperBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(existingEvent == nil ? "NIEUW PROGRAMMA" : "AFSPRAAK WIJZIGEN")
                                .font(VPROFont.masthead(26))
                                .foregroundStyle(VPROColor.ink)
                            Spacer()
                            VPROStampBadge(
                                text: category.shortCode,
                                background: Color(hex: category.accentHex),
                                foreground: VPROColor.contrastingInk(forHex: category.accentHex)
                            )
                        }

                        // Titel
                        VStack(alignment: .leading, spacing: 6) {
                            Text("TITEL")
                                .font(VPROFont.mono(11, weight: .black))
                            TextField("Bijv. Voetbaltraining of Zwemles", text: $title)
                                .font(VPROFont.body(16, weight: .bold))
                                .padding(11)
                                .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                        }

                        // Gezinsleden
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("VOOR WIE? (LEEG = HELE GEZIN)")
                                    .font(VPROFont.mono(11, weight: .black))
                                Spacer()
                                if !selectedMemberIDs.isEmpty {
                                    Button("HELE GEZIN") {
                                        VPROHaptics.tap()
                                        selectedMemberIDs.removeAll()
                                    }
                                    .font(VPROFont.mono(10.5, weight: .black))
                                    .foregroundStyle(VPROColor.red)
                                }
                            }

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(members) { member in
                                        let active = selectedMemberIDs.contains(member.id)
                                        Button {
                                            VPROHaptics.tap()
                                            if active {
                                                selectedMemberIDs.remove(member.id)
                                            } else {
                                                selectedMemberIDs.insert(member.id)
                                            }
                                        } label: {
                                            VStack(spacing: 4) {
                                                MemberAvatarBadge(
                                                    member: member,
                                                    size: 48,
                                                    showShadow: active,
                                                    isSelected: active
                                                )
                                                .opacity(selectedMemberIDs.isEmpty || active ? 1.0 : 0.45)

                                                Text(member.name.uppercased())
                                                    .font(VPROFont.mono(10, weight: .black))
                                                    .foregroundStyle(VPROColor.ink)
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.vertical, 3)
                            }
                        }

                        // Tijd & Datum
                        VStack(alignment: .leading, spacing: 10) {
                            Toggle(isOn: $isAllDay) {
                                Text("HELE DAG")
                                    .font(VPROFont.mono(12, weight: .black))
                            }
                            .tint(VPROColor.red)

                            DatePicker(
                                "Start",
                                selection: $startDate,
                                displayedComponents: isAllDay ? [.date] : [.date, .hourAndMinute]
                            )
                            .font(VPROFont.body(15, weight: .semibold))
                            .onChange(of: startDate) { _, newStart in
                                if endDate <= newStart {
                                    endDate = newStart.addingTimeInterval(3600)
                                }
                            }

                            if !isAllDay {
                                DatePicker(
                                    "Einde",
                                    selection: $endDate,
                                    in: startDate...,
                                    displayedComponents: [.date, .hourAndMinute]
                                )
                                .font(VPROFont.body(15, weight: .semibold))
                            }
                        }
                        .padding(12)
                        .vproCard(fill: VPROColor.card, shadowOffset: 3)

                        // Categorie
                        VStack(alignment: .leading, spacing: 8) {
                            Text("RUBRIEK")
                                .font(VPROFont.mono(11, weight: .black))
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(EventCategory.allCases) { cat in
                                    let active = category == cat
                                    Button {
                                        VPROHaptics.tap()
                                        category = cat
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: cat.symbolName)
                                                .font(.system(size: 13, weight: .bold))
                                            Text(cat.rawValue.uppercased())
                                                .font(VPROFont.mono(10.5, weight: .black))
                                                .lineLimit(1)
                                            Spacer(minLength: 0)
                                        }
                                        .foregroundStyle(
                                            active
                                                ? VPROColor.contrastingInk(forHex: cat.accentHex)
                                                : VPROColor.ink
                                        )
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 9)
                                        .background(active ? Color(hex: cat.accentHex) : VPROColor.card)
                                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // Herhaling & Herinnering
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("HERHALING")
                                    .font(VPROFont.mono(11, weight: .black))
                                Spacer()
                                Picker("Herhaling", selection: $recurrence) {
                                    ForEach(RecurrenceRule.allCases) { rule in
                                        Text(rule.rawValue).tag(rule)
                                    }
                                }
                                .tint(VPROColor.blue)
                            }

                            VPROZigZagDivider(color: VPROColor.ink.opacity(0.3))

                            VStack(alignment: .leading, spacing: 6) {
                                Text("SEINTJE VOORAF")
                                    .font(VPROFont.mono(11, weight: .black))
                                HStack(spacing: 6) {
                                    ForEach(reminderOptions, id: \.minutes) { opt in
                                        let active = reminderMinutes == opt.minutes
                                        Button(opt.label.uppercased()) {
                                            VPROHaptics.tap()
                                            reminderMinutes = opt.minutes
                                        }
                                        .font(VPROFont.mono(10.5, weight: .black))
                                        .foregroundStyle(active ? VPROColor.creamInk : VPROColor.ink)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 7)
                                        .background(active ? VPROColor.blue : VPROColor.paper)
                                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.6))
                                    }
                                }
                            }

                            Toggle(isOn: $isHighlighted) {
                                HStack(spacing: 6) {
                                    Text("STEMPEL 'UITGELICHT!'")
                                        .font(VPROFont.mono(11.5, weight: .black))
                                    VPROStampBadge(text: "TIP", background: VPROColor.red, foreground: VPROColor.creamInk)
                                }
                            }
                            .tint(VPROColor.red)
                        }
                        .padding(12)
                        .vproCard(fill: VPROColor.card, shadowOffset: 3)

                        // Locatie & Notities
                        VStack(alignment: .leading, spacing: 8) {
                            Text("LOCATIE")
                                .font(VPROFont.mono(11, weight: .black))
                            TextField("Bijv. Sportpark of Thuis", text: $location)
                                .padding(10)
                                .vproCard(fill: VPROColor.card, shadowOffset: 2.5)

                            Text("NOTITIES VOOR DE REDACTIE")
                                .font(VPROFont.mono(11, weight: .black))
                                .padding(.top, 4)
                            TextField("Wat moet er mee? Wie rijdt er?", text: $notes, axis: .vertical)
                                .lineLimit(3...5)
                                .padding(10)
                                .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                        }

                        Button {
                            saveEvent()
                        } label: {
                            Text(existingEvent == nil ? "OP SPOORBOEKJE ZETTEN" : "WIJZIGINGEN OPSLAAN")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(VPROButtonStyle(fill: VPROColor.red, foreground: VPROColor.creamInk))
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .padding(.top, 4)
                    }
                    .padding(18)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuleer") { dismiss() }
                }
            }
            .onAppear {
                populateFields()
            }
        }
    }

    private func populateFields() {
        if let existing = existingEvent {
            title = existing.title
            startDate = existing.startDate
            endDate = existing.endDate
            isAllDay = existing.isAllDay
            location = existing.location
            notes = existing.notes
            category = existing.category
            recurrence = existing.recurrence
            selectedMemberIDs = Set(existing.memberIDs)
            isHighlighted = existing.isHighlighted
            reminderMinutes = existing.reminderMinutesBefore
        } else {
            let cal = Calendar.dutchMondayFirst
            let base = cal.date(bySettingHour: 16, minute: 0, second: 0, of: defaultDate) ?? defaultDate
            startDate = base
            endDate = base.addingTimeInterval(3600)
        }
    }

    private func saveEvent() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        let target: CalendarEvent
        if let existing = existingEvent {
            existing.title = trimmedTitle
            existing.startDate = startDate
            existing.endDate = max(endDate, startDate.addingTimeInterval(900))
            existing.isAllDay = isAllDay
            existing.location = location.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.category = category
            existing.recurrence = recurrence
            existing.memberIDs = Array(selectedMemberIDs)
            existing.isHighlighted = isHighlighted
            existing.reminderMinutesBefore = reminderMinutes
            target = existing
        } else {
            let newEvent = CalendarEvent(
                title: trimmedTitle,
                startDate: startDate,
                endDate: max(endDate, startDate.addingTimeInterval(900)),
                isAllDay: isAllDay,
                location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                category: category,
                recurrence: recurrence,
                memberIDs: Array(selectedMemberIDs),
                isHighlighted: isHighlighted,
                reminderMinutesBefore: reminderMinutes
            )
            modelContext.insert(newEvent)
            target = newEvent
        }

        try? modelContext.save()
        Task {
            await NotificationService.shared.scheduleReminder(for: target)
        }
        VPROHaptics.success()
        dismiss()
    }
}
