import SwiftData
import SwiftUI

/// Hoofdscherm 2: Poster-stijl Nederlands maandoverzicht met gekleurde kanaalstippen per gezinslid.
struct MaandbladView: View {
    @Query(sort: \FamilyMember.sortOrder) private var members: [FamilyMember]
    @Query private var events: [CalendarEvent]

    @Binding var selectedDate: Date
    @Binding var selectedMemberIDs: Set<UUID>
    let onAddEvent: (Date) -> Void
    let onSelectEvent: (CalendarEvent) -> Void

    @State private var displayedMonth: Date = Date()

    private let cal = Calendar.dutchMondayFirst
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var gridDates: [Date] {
        DutchDateFormatter.monthGridDates(for: displayedMonth)
    }

    private var selectedDayEvents: [ScheduledOccurrence] {
        EventScheduleEngine.occurrences(
            for: selectedDate,
            from: events,
            selectedMemberIDs: selectedMemberIDs
        )
    }

    var body: some View {
        ZStack {
            VPROPaperBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    monthHeader
                    memberLegendBar
                    posterCalendarGrid
                    selectedDayProgram
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 104)
            }
        }
        .onAppear {
            displayedMonth = selectedDate
        }
    }

    // MARK: - Month Poster Header

    private var monthHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MAANDBLAD")
                        .font(VPROFont.mono(11, weight: .black))
                        .foregroundStyle(VPROColor.red)
                    Text(DutchDateFormatter.monthYear.string(from: displayedMonth).uppercased())
                        .font(VPROFont.masthead(30))
                        .foregroundStyle(VPROColor.ink)
                }

                Spacer()

                HStack(spacing: 6) {
                    Button {
                        VPROHaptics.tap()
                        if let prev = cal.date(byAdding: .month, value: -1, to: displayedMonth) {
                            displayedMonth = prev
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(VPROColor.ink)
                            .frame(width: 34, height: 34)
                            .background(VPROColor.yellow)
                            .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
                    }
                    .buttonStyle(.plain)

                    Button {
                        VPROHaptics.tap()
                        displayedMonth = Date()
                        selectedDate = Date()
                    } label: {
                        Text("NU")
                            .font(VPROFont.mono(11, weight: .black))
                            .foregroundStyle(VPROColor.creamInk)
                            .frame(width: 34, height: 34)
                            .background(VPROColor.blue)
                            .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
                    }
                    .buttonStyle(.plain)

                    Button {
                        VPROHaptics.tap()
                        if let next = cal.date(byAdding: .month, value: 1, to: displayedMonth) {
                            displayedMonth = next
                        }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(VPROColor.ink)
                            .frame(width: 34, height: 34)
                            .background(VPROColor.yellow)
                            .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }

            VPROTestCardBar(height: 6)
        }
    }

    // MARK: - Compact Member Filter Legend

    private var memberLegendBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    VPROHaptics.tap()
                    selectedMemberIDs.removeAll()
                } label: {
                    Text("ALLE")
                        .font(VPROFont.mono(11, weight: .black))
                        .foregroundStyle(selectedMemberIDs.isEmpty ? VPROColor.creamInk : VPROColor.ink)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(selectedMemberIDs.isEmpty ? VPROColor.ink : VPROColor.card)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                }
                .buttonStyle(.plain)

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
                        HStack(spacing: 5) {
                            Circle()
                                .fill(Color(hex: member.colorHex))
                                .frame(width: 9, height: 9)
                                .overlay(Circle().stroke(VPROColor.ink, lineWidth: 1))
                            Text(member.name.uppercased())
                                .font(VPROFont.mono(11, weight: .black))
                                .foregroundStyle(active ? VPROColor.creamInk : VPROColor.ink)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(active ? VPROColor.ink : VPROColor.card)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 7-Column Poster Grid

    private var posterCalendarGrid: some View {
        VStack(spacing: 6) {
            // Dagheaders MA..ZO (ZO in VPRO Signaalrood)
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(DutchDateFormatter.weekdayHeaders.enumerated()), id: \.offset) { index, label in
                    Text(label)
                        .font(VPROFont.mono(11, weight: .black))
                        .foregroundStyle(index == 6 ? VPROColor.red : VPROColor.creamInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(index == 6 ? VPROColor.yellow : VPROColor.teletekstBlack)
                        .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.5))
                }
            }

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(gridDates, id: \.self) { day in
                    let inMonth = cal.isDate(day, equalTo: displayedMonth, toGranularity: .month)
                    let isSelected = cal.isDate(day, inSameDayAs: selectedDate)
                    let isToday = cal.isDateInToday(day)
                    let isSunday = cal.component(.weekday, from: day) == 1
                    let items = EventScheduleEngine.occurrences(
                        for: day,
                        from: events,
                        selectedMemberIDs: selectedMemberIDs
                    )

                    Button {
                        VPROHaptics.tap()
                        withAnimation(.easeOut(duration: 0.14)) {
                            selectedDate = day
                        }
                    } label: {
                        VStack(spacing: 4) {
                            HStack {
                                Text("\(cal.component(.day, from: day))")
                                    .font(VPROFont.headline(16))
                                    .foregroundStyle(
                                        isSelected
                                            ? VPROColor.creamInk
                                            : (isSunday ? VPROColor.red : VPROColor.ink)
                                    )
                                Spacer(minLength: 0)
                                if isToday && !isSelected {
                                    Circle()
                                        .fill(VPROColor.red)
                                        .frame(width: 6, height: 6)
                                }
                            }

                            Spacer(minLength: 0)

                            // Gekleurde balkjes voor activiteiten
                            HStack(spacing: 2) {
                                ForEach(Array(items.prefix(4).enumerated()), id: \.offset) { _, occ in
                                    RoundedRectangle(cornerRadius: 1)
                                        .fill(dotColor(for: occ.event))
                                        .frame(height: 5)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 1)
                                                .stroke(isSelected ? VPROColor.creamInk : Color.clear, lineWidth: 0.5)
                                        )
                                }
                            }
                        }
                        .padding(5)
                        .frame(height: 52)
                        .background(
                            isSelected
                                ? VPROColor.red
                                : (isToday ? VPROColor.yellow.opacity(0.35) : VPROColor.card)
                        )
                        .opacity(inMonth ? 1.0 : 0.35)
                        .overlay(
                            Rectangle()
                                .stroke(
                                    isSelected ? VPROColor.ink : VPROColor.ink.opacity(0.28),
                                    lineWidth: isSelected ? 2.4 : 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(10)
        .vproCard(fill: VPROColor.paper, shadowOffset: 4)
    }

    // MARK: - Selected Day Program Drawer

    private var selectedDayProgram: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(DutchDateFormatter.fullDayHeader.string(from: selectedDate).uppercased())
                        .font(VPROFont.masthead(20))
                        .foregroundStyle(VPROColor.ink)
                    Text("\(selectedDayEvents.count) PROGRAMMA-ONDERDELEN")
                        .font(VPROFont.mono(10.5, weight: .bold))
                        .foregroundStyle(VPROColor.blue)
                }

                Spacer()

                Button {
                    VPROHaptics.stamp()
                    onAddEvent(selectedDate)
                } label: {
                    Label("NIEUW", systemImage: "plus")
                }
                .buttonStyle(VPROButtonStyle(fill: VPROColor.yellow, foreground: VPROColor.darkInk))
            }

            if selectedDayEvents.isEmpty {
                HStack(spacing: 12) {
                    Image("VignetteRustdag")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(VPROColor.ink, lineWidth: 1.8))
                    Text("Nog geen afspraken op deze dag. Tik op NIEUW om iets op het spoorboekje te zetten.")
                        .font(VPROFont.body(14))
                        .foregroundStyle(VPROColor.ink.opacity(0.8))
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .vproCard(fill: VPROColor.card, shadowOffset: 3)
            } else {
                ForEach(selectedDayEvents) { occ in
                    Button {
                        VPROHaptics.tap()
                        onSelectEvent(occ.event)
                    } label: {
                        HStack(spacing: 10) {
                            Rectangle()
                                .fill(dotColor(for: occ.event))
                                .frame(width: 6)

                            Text(
                                occ.event.isAllDay
                                    ? "DAG"
                                    : DutchDateFormatter.timeOnly.string(from: occ.occurrenceStart)
                            )
                            .font(VPROFont.mono(13, weight: .black))
                            .foregroundStyle(VPROColor.ink)
                            .frame(width: 48, alignment: .leading)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(occ.event.title)
                                    .font(VPROFont.headline(16))
                                    .foregroundStyle(VPROColor.ink)
                                    .lineLimit(1)
                                if !occ.event.location.isEmpty {
                                    Text(occ.event.location)
                                        .font(VPROFont.body(12.5))
                                        .foregroundStyle(VPROColor.ink.opacity(0.7))
                                        .lineLimit(1)
                                }
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .black))
                                .foregroundStyle(VPROColor.ink)
                        }
                        .padding(10)
                        .vproCard(fill: VPROColor.card, shadowOffset: 3)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func dotColor(for event: CalendarEvent) -> Color {
        if let firstID = event.memberIDs.first,
           let member = members.first(where: { $0.id == firstID }) {
            return Color(hex: member.colorHex)
        }
        return Color(hex: event.category.accentHex)
    }
}
