import SwiftData
import SwiftUI

/// Hoofdscherm 1: Het VPRO Gids 'Spoorboekje' — dag- en weekoverzicht voor het hele gezin.
struct SpoorboekjeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FamilyMember.sortOrder) private var members: [FamilyMember]
    @Query private var events: [CalendarEvent]
    @Query private var dinnerPlans: [DinnerPlan]

    @Binding var selectedDate: Date
    @Binding var selectedMemberIDs: Set<UUID>
    let onAddEvent: (Date) -> Void
    let onSelectEvent: (CalendarEvent) -> Void

    @AppStorage("vproBannerAsset") private var bannerAsset: String = "HeroBanner"
    @State private var showCoverBanner = true
    @State private var editingDinner = false
    @State private var dinnerDishDraft = ""
    @State private var dinnerChefDraft = ""

    private let cal = Calendar.dutchMondayFirst

    private var weekDays: [Date] {
        DutchDateFormatter.weekDays(containing: selectedDate)
    }

    private var dayOccurrences: [ScheduledOccurrence] {
        EventScheduleEngine.occurrences(
            for: selectedDate,
            from: events,
            selectedMemberIDs: selectedMemberIDs
        )
    }

    private var nextBroadcast: ScheduledOccurrence? {
        EventScheduleEngine.nextBroadcast(from: events)
    }

    private var todaysDinner: DinnerPlan? {
        let target = cal.startOfDay(for: selectedDate)
        return dinnerPlans.first { cal.isDate($0.dayDate, inSameDayAs: target) }
    }

    var body: some View {
        ZStack {
            VPROPaperBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    mastheadHeader
                    VPROTeletekstTicker(nextOccurrence: nextBroadcast) {
                        if let next = nextBroadcast {
                            selectedDate = next.occurrenceStart
                            onSelectEvent(next.event)
                        }
                    }

                    if showCoverBanner {
                        editorialHeroBanner
                    }

                    channelFilterStrip
                    weekStripCard
                    dinnerBannerCard
                    programScheduleSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 104)
            }
        }
        .sheet(isPresented: $editingDinner) {
            dinnerEditorSheet
        }
    }

    // MARK: - Masthead

    private var mastheadHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text("GEZINSGIDS")
                            .font(VPROFont.masthead(34))
                            .tracking(-0.5)
                            .foregroundStyle(VPROColor.ink)
                        VPROStampBadge(
                            text: "WK \(DutchDateFormatter.weekNumber(for: selectedDate))",
                            background: VPROColor.yellow,
                            foreground: VPROColor.darkInk,
                            rotation: -3
                        )
                    }
                    Text("OMROEPBLAD & SPOORBOEKJE VOOR THUIS")
                        .font(VPROFont.mono(10.5, weight: .bold))
                        .foregroundStyle(VPROColor.ink.opacity(0.7))
                }

                Spacer()

                Button {
                    VPROHaptics.stamp()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                        selectedDate = Date()
                    }
                } label: {
                    Text("VANDAAG")
                        .font(VPROFont.mono(11, weight: .black))
                        .foregroundStyle(VPROColor.creamInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(VPROColor.red)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
                        .background(Rectangle().fill(VPROColor.ink).offset(x: 2.5, y: 2.5))
                }
                .buttonStyle(.plain)
            }

            VPROTestCardBar(height: 8)
        }
    }

    // MARK: - Nano Banana Hero Banner

    private var editorialHeroBanner: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                Image(bannerAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .clipped()

                Button {
                    VPROHaptics.tap()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showCoverBanner = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(VPROColor.darkInk)
                        .padding(6)
                        .background(VPROColor.yellow)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                }
                .padding(8)
            }

            HStack {
                Text("EDITIE \(DutchDateFormatter.monthYear.string(from: selectedDate).uppercased())")
                    .font(VPROFont.mono(11, weight: .black))
                    .foregroundStyle(VPROColor.creamInk)
                Spacer()
                Button {
                    VPROHaptics.tap()
                    withAnimation(.easeInOut(duration: 0.18)) {
                        bannerAsset = (bannerAsset == "HeroBanner") ? "HeroBannerKlareLijn" : "HeroBanner"
                    }
                } label: {
                    Text(bannerAsset == "HeroBanner" ? "OMSLAG: DUMBAR ↻" : "OMSLAG: KLARE LIJN ↻")
                        .font(VPROFont.mono(10, weight: .black))
                        .foregroundStyle(VPROColor.teletekstYellow)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(VPROColor.teletekstBlack)
        }
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    // MARK: - Channel Filter Strip (Family Members)

    private var channelFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // "Alle kanalen" filterknop
                let allActive = selectedMemberIDs.isEmpty
                Button {
                    VPROHaptics.tap()
                    withAnimation(.easeOut(duration: 0.16)) {
                        selectedMemberIDs.removeAll()
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(allActive ? VPROColor.ink : VPROColor.card)
                                .frame(width: 48, height: 48)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .strokeBorder(VPROColor.ink, lineWidth: 2.2)
                                )
                            Image(systemName: "tv.and.mediabox")
                                .font(.system(size: 20, weight: .black))
                                .foregroundStyle(allActive ? VPROColor.yellow : VPROColor.ink)
                        }
                        Text("ALLES")
                            .font(VPROFont.mono(10, weight: .black))
                            .foregroundStyle(VPROColor.ink)
                    }
                }
                .buttonStyle(.plain)

                ForEach(members) { member in
                    let isSelected = selectedMemberIDs.contains(member.id)
                    Button {
                        VPROHaptics.tap()
                        withAnimation(.easeOut(duration: 0.16)) {
                            if isSelected {
                                selectedMemberIDs.remove(member.id)
                            } else {
                                selectedMemberIDs.insert(member.id)
                            }
                        }
                    } label: {
                        VStack(spacing: 4) {
                            MemberAvatarBadge(
                                member: member,
                                size: 48,
                                showShadow: isSelected,
                                isSelected: isSelected
                            )
                            .opacity(selectedMemberIDs.isEmpty || isSelected ? 1.0 : 0.45)

                            HStack(spacing: 3) {
                                Circle()
                                    .fill(Color(hex: member.colorHex))
                                    .frame(width: 7, height: 7)
                                Text(member.name.uppercased())
                                    .font(VPROFont.mono(10, weight: .black))
                                    .foregroundStyle(VPROColor.ink)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 2)
        }
    }

    // MARK: - 7-Day Week Strip

    private var weekStripCard: some View {
        VStack(spacing: 10) {
            HStack {
                Button {
                    VPROHaptics.tap()
                    if let prev = cal.date(byAdding: .day, value: -7, to: selectedDate) {
                        selectedDate = prev
                    }
                } label: {
                    Image(systemName: "arrowtriangle.left.fill")
                        .font(.system(size: 13, weight: .black))
                        .foregroundStyle(VPROColor.ink)
                        .padding(7)
                        .background(VPROColor.yellow)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                }
                .buttonStyle(.plain)

                Spacer()

                Text(DutchDateFormatter.fullDayHeader.string(from: selectedDate).uppercased())
                    .font(VPROFont.headline(17))
                    .foregroundStyle(VPROColor.ink)

                Spacer()

                Button {
                    VPROHaptics.tap()
                    if let next = cal.date(byAdding: .day, value: 7, to: selectedDate) {
                        selectedDate = next
                    }
                } label: {
                    Image(systemName: "arrowtriangle.right.fill")
                        .font(.system(size: 13, weight: .black))
                        .foregroundStyle(VPROColor.ink)
                        .padding(7)
                        .background(VPROColor.yellow)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 5) {
                ForEach(weekDays, id: \.self) { day in
                    let isSelected = cal.isDate(day, inSameDayAs: selectedDate)
                    let isToday = cal.isDateInToday(day)
                    let isSunday = cal.component(.weekday, from: day) == 1
                    let dayEvents = EventScheduleEngine.occurrences(
                        for: day,
                        from: events,
                        selectedMemberIDs: selectedMemberIDs
                    )

                    Button {
                        VPROHaptics.tap()
                        withAnimation(.easeOut(duration: 0.15)) {
                            selectedDate = day
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(DutchDateFormatter.shortWeekday.string(from: day).prefix(2).uppercased())
                                .font(VPROFont.mono(10, weight: .black))
                                .foregroundStyle(
                                    isSelected
                                        ? VPROColor.creamInk
                                        : (isSunday ? VPROColor.red : VPROColor.ink.opacity(0.75))
                                )

                            Text("\(cal.component(.day, from: day))")
                                .font(VPROFont.masthead(20))
                                .foregroundStyle(isSelected ? VPROColor.creamInk : VPROColor.ink)

                            // Gekleurde kanaalstippen onder de dag
                            HStack(spacing: 2.5) {
                                ForEach(Array(dayEvents.prefix(3).enumerated()), id: \.offset) { _, occ in
                                    Circle()
                                        .fill(eventDotColor(for: occ.event))
                                        .frame(width: 5.5, height: 5.5)
                                        .overlay(
                                            Circle().stroke(isSelected ? VPROColor.creamInk : Color.clear, lineWidth: 0.7)
                                        )
                                }
                                if dayEvents.isEmpty {
                                    Circle().fill(Color.clear).frame(width: 5.5, height: 5.5)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            isSelected
                                ? VPROColor.red
                                : (isToday ? VPROColor.yellow.opacity(0.45) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .strokeBorder(
                                    isSelected || isToday ? VPROColor.ink : VPROColor.ink.opacity(0.2),
                                    lineWidth: isSelected ? 2.2 : 1.2
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    // MARK: - "Wat eten we vanavond?" Banner

    private var dinnerBannerCard: some View {
        Button {
            VPROHaptics.tap()
            dinnerDishDraft = todaysDinner?.dishTitle ?? ""
            dinnerChefDraft = todaysDinner?.chefName ?? (members.first?.name ?? "Gezin")
            editingDinner = true
        } label: {
            HStack(spacing: 12) {
                Image("VignetteKoken")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(VPROColor.ink, lineWidth: 1.8))

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("WAT ETEN WE?")
                            .font(VPROFont.mono(10.5, weight: .black))
                            .foregroundStyle(VPROColor.red)
                        if let dinner = todaysDinner, !dinner.chefName.isEmpty {
                            Text("• KOK: \(dinner.chefName.uppercased())")
                                .font(VPROFont.mono(10, weight: .bold))
                                .foregroundStyle(VPROColor.ink.opacity(0.75))
                        }
                    }

                    Text(todaysDinner?.dishTitle ?? "Nog niets ingevuld — tik om het menu te kiezen")
                        .font(VPROFont.headline(16))
                        .foregroundStyle(VPROColor.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)
                Image(systemName: "pencil.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(VPROColor.ink)
            }
            .padding(10)
            .vproCard(fill: VPROColor.yellow.opacity(0.28), shadowOffset: 3.5)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Spoorboekje Program List

    private var programScheduleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("SPOORBOEKJE")
                    .font(VPROFont.masthead(22))
                    .foregroundStyle(VPROColor.ink)
                Text("(\(dayOccurrences.count))")
                    .font(VPROFont.mono(13, weight: .black))
                    .foregroundStyle(VPROColor.red)
                Spacer()
                if !showCoverBanner {
                    Button("OMSLAG TONEN") {
                        withAnimation { showCoverBanner = true }
                    }
                    .font(VPROFont.mono(10, weight: .bold))
                    .foregroundStyle(VPROColor.blue)
                }
            }

            VPROZigZagDivider(color: VPROColor.ink.opacity(0.75))

            if dayOccurrences.isEmpty {
                emptyDayCard
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(dayOccurrences) { occurrence in
                        SpoorboekjeEventRow(
                            occurrence: occurrence,
                            members: assignedMembers(for: occurrence.event),
                            accentColor: eventDotColor(for: occurrence.event),
                            onTap: { onSelectEvent(occurrence.event) },
                            onToggleComplete: {
                                VPROHaptics.success()
                                occurrence.event.isCompleted.toggle()
                                try? modelContext.save()
                            }
                        )
                    }
                }
            }
        }
    }

    private var emptyDayCard: some View {
        VStack(spacing: 12) {
            Image("VignetteRustdag")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(VPROColor.ink, lineWidth: 2))

            Text("GEEN UITZENDINGEN VANDAAG")
                .font(VPROFont.masthead(20))
                .foregroundStyle(VPROColor.ink)

            Text("Tijd voor een kop koffie, een stapel VPRO Gidsen of een spontane gezinsactiviteit.")
                .font(VPROFont.body(14))
                .foregroundStyle(VPROColor.ink.opacity(0.75))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            Button {
                VPROHaptics.stamp()
                onAddEvent(selectedDate)
            } label: {
                Label("AFSPRAAK INPLANNEN", systemImage: "plus")
            }
            .buttonStyle(VPROButtonStyle(fill: VPROColor.blue, foreground: VPROColor.creamInk))
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    // MARK: - Dinner Editor Sheet

    private var dinnerEditorSheet: some View {
        NavigationStack {
            ZStack {
                VPROPaperBackground()
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        Image("VignetteKoken")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(VPROColor.ink, lineWidth: 2))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("WEEKMENU")
                                .font(VPROFont.masthead(24))
                            Text(DutchDateFormatter.fullDayHeader.string(from: selectedDate).uppercased())
                                .font(VPROFont.mono(11, weight: .bold))
                                .foregroundStyle(VPROColor.red)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("GERECHT")
                            .font(VPROFont.mono(11, weight: .black))
                        TextField("Bijv. Stamppot boerenkool met worst", text: $dinnerDishDraft)
                            .font(VPROFont.body(16, weight: .semibold))
                            .padding(12)
                            .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("WIE KOOKT ER?")
                            .font(VPROFont.mono(11, weight: .black))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(members.map(\.name) + ["Hele Gezin"], id: \.self) { chef in
                                    let selected = dinnerChefDraft == chef
                                    Button(chef.uppercased()) {
                                        VPROHaptics.tap()
                                        dinnerChefDraft = chef
                                    }
                                    .font(VPROFont.mono(11.5, weight: .black))
                                    .foregroundStyle(selected ? VPROColor.creamInk : VPROColor.ink)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selected ? VPROColor.blue : VPROColor.card)
                                    .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
                                }
                            }
                        }
                    }

                    Spacer()

                    Button {
                        saveDinner()
                        editingDinner = false
                    } label: {
                        Text("MENU OPSLAAN")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(VPROButtonStyle(fill: VPROColor.red, foreground: VPROColor.creamInk))
                    .disabled(dinnerDishDraft.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(18)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Sluiten") { editingDinner = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers

    private func assignedMembers(for event: CalendarEvent) -> [FamilyMember] {
        let ids = Set(event.memberIDs)
        guard !ids.isEmpty else { return members }
        return members.filter { ids.contains($0.id) }
    }

    private func eventDotColor(for event: CalendarEvent) -> Color {
        if let firstID = event.memberIDs.first,
           let member = members.first(where: { $0.id == firstID }) {
            return Color(hex: member.colorHex)
        }
        return Color(hex: event.category.accentHex)
    }

    private func saveDinner() {
        let trimmed = dinnerDishDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if let existing = todaysDinner {
            existing.dishTitle = trimmed
            existing.chefName = dinnerChefDraft
        } else {
            let plan = DinnerPlan(dayDate: selectedDate, dishTitle: trimmed, chefName: dinnerChefDraft)
            modelContext.insert(plan)
        }
        try? modelContext.save()
        VPROHaptics.success()
    }
}

/// Eén programma-item in het Spoorboekje met tijdskolom, kanaalstreep, avatars en afvinkknop.
struct SpoorboekjeEventRow: View {
    let occurrence: ScheduledOccurrence
    let members: [FamilyMember]
    let accentColor: Color
    let onTap: () -> Void
    let onToggleComplete: () -> Void

    private var event: CalendarEvent { occurrence.event }

    var body: some View {
        HStack(spacing: 0) {
            // Linker tijd- en kanaalkolom (klassiek VPRO Gids spoorboekje!)
            VStack(alignment: .center, spacing: 4) {
                if event.isAllDay {
                    Text("HELE")
                        .font(VPROFont.mono(10.5, weight: .black))
                    Text("DAG")
                        .font(VPROFont.mono(10.5, weight: .black))
                } else {
                    Text(DutchDateFormatter.timeOnly.string(from: occurrence.occurrenceStart))
                        .font(VPROFont.mono(14, weight: .black))
                    Text(DutchDateFormatter.timeOnly.string(from: occurrence.occurrenceEnd))
                        .font(VPROFont.mono(10.5, weight: .semibold))
                        .opacity(0.75)
                }

                Spacer(minLength: 2)

                Text(event.category.shortCode)
                    .font(VPROFont.mono(9.5, weight: .black))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(VPROColor.ink)
                    .foregroundStyle(VPROColor.creamInk)
            }
            .foregroundStyle(VPROColor.ink)
            .frame(width: 64)
            .padding(.vertical, 12)
            .background(accentColor.opacity(0.22))
            .overlay(
                Rectangle()
                    .fill(accentColor)
                    .frame(width: 6),
                alignment: .leading
            )

            Rectangle()
                .fill(VPROColor.ink)
                .frame(width: 2)

            // Rechter inhoudsblok
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 6) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            if event.isHighlighted {
                                VPROStampBadge(
                                    text: "UITGELICHT!",
                                    background: VPROColor.red,
                                    foreground: VPROColor.creamInk,
                                    rotation: -1.8
                                )
                            }
                            if event.isWholeFamily {
                                VPROStampBadge(
                                    text: "HELE GEZIN",
                                    background: VPROColor.orange,
                                    foreground: VPROColor.creamInk,
                                    rotation: 1.2
                                )
                            }
                            if event.recurrence != .none {
                                Label(event.recurrence.rawValue.uppercased(), systemImage: "repeat")
                                    .font(VPROFont.mono(9.5, weight: .bold))
                                    .foregroundStyle(VPROColor.blue)
                            }
                        }

                        Text(event.title)
                            .font(VPROFont.headline(18))
                            .foregroundStyle(VPROColor.ink)
                            .strikethrough(event.isCompleted, color: VPROColor.red)
                    }

                    Spacer(minLength: 4)

                    Button(action: onToggleComplete) {
                        Image(systemName: event.isCompleted ? "checkmark.square.fill" : "square")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(event.isCompleted ? VPROColor.teal : VPROColor.ink)
                    }
                    .buttonStyle(.plain)
                }

                if !event.location.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(VPROColor.red)
                        Text(event.location)
                            .font(VPROFont.body(13, weight: .semibold))
                            .foregroundStyle(VPROColor.ink.opacity(0.8))
                            .lineLimit(1)
                    }
                }

                // Gezinsleden-avatars
                HStack(spacing: -6) {
                    ForEach(members.prefix(4)) { member in
                        MemberAvatarBadge(member: member, size: 26, showShadow: false)
                    }
                    Spacer()
                    Image(systemName: event.category.symbolName)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(VPROColor.ink.opacity(0.6))
                }
                .padding(.top, 2)
            }
            .padding(11)
        }
        .opacity(event.isCompleted ? 0.65 : 1.0)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
        .contentShape(Rectangle())
        .onTapGesture {
            VPROHaptics.tap()
            onTap()
        }
    }
}
