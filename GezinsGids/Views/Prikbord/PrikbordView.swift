import SwiftData
import SwiftUI

/// Hoofdscherm 3: Het Villa Achterwerk-geïnspireerde Prikbord met briefjes, boodschappen, klusjes en weekmenu.
struct PrikbordView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BulletinNote.createdAt, order: .reverse) private var notes: [BulletinNote]
    @Query(sort: \DinnerPlan.dayDate) private var dinnerPlans: [DinnerPlan]
    @Query(sort: \FamilyMember.sortOrder) private var members: [FamilyMember]

    @State private var selectedCategory: NoteCategory?
    @State private var showNewNoteSheet = false
    @State private var newTitle = ""
    @State private var newBody = ""
    @State private var newCategory: NoteCategory = .boodschap
    @State private var newAuthor = "Yvette"

    private let cal = Calendar.dutchMondayFirst
    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var filteredNotes: [BulletinNote] {
        guard let cat = selectedCategory else { return notes }
        return notes.filter { $0.category == cat }
    }

    private var upcomingDinners: [DinnerPlan] {
        let today = cal.startOfDay(for: Date())
        return dinnerPlans.filter { $0.dayDate >= today }.prefix(5).map { $0 }
    }

    var body: some View {
        ZStack {
            VPROPaperBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    weeklyDinnerCard
                    categoryFilterRow
                    stickyNotesWall
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 104)
            }
        }
        .sheet(isPresented: $showNewNoteSheet) {
            newNoteSheet
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("PRIKBORD")
                        .font(VPROFont.masthead(34))
                        .foregroundStyle(VPROColor.ink)
                    Text("VILLA ACHTERWERK-HOEK VOOR MEMO'S & KLUSJES")
                        .font(VPROFont.mono(10.5, weight: .bold))
                        .foregroundStyle(VPROColor.ink.opacity(0.7))
                }
                Spacer()
                Button {
                    VPROHaptics.stamp()
                    newAuthor = members.first?.name ?? "Gezin"
                    showNewNoteSheet = true
                } label: {
                    Label("PRIK", systemImage: "pin.fill")
                }
                .buttonStyle(VPROButtonStyle(fill: VPROColor.yellow, foreground: VPROColor.darkInk))
            }
            VPROTestCardBar(height: 6)
        }
    }

    // MARK: - Weekly Dinner Board

    private var weeklyDinnerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image("VignetteKoken")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 58, height: 58)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(VPROColor.ink, lineWidth: 2))

                VStack(alignment: .leading, spacing: 2) {
                    VPROStampBadge(
                        text: "KEUKENREDACTIE",
                        background: VPROColor.red,
                        foreground: VPROColor.creamInk,
                        rotation: -1.5
                    )
                    Text("WAT ETEN WE DEZE WEEK?")
                        .font(VPROFont.masthead(20))
                        .foregroundStyle(VPROColor.ink)
                }
                Spacer()
            }

            if upcomingDinners.isEmpty {
                Text("Vul het avondeten in via het Spoorboekje!")
                    .font(VPROFont.body(14))
                    .foregroundStyle(VPROColor.ink.opacity(0.75))
            } else {
                VStack(spacing: 6) {
                    ForEach(upcomingDinners) { plan in
                        HStack(spacing: 8) {
                            Text(DutchDateFormatter.shortWeekday.string(from: plan.dayDate).prefix(2).uppercased())
                                .font(VPROFont.mono(11, weight: .black))
                                .foregroundStyle(VPROColor.creamInk)
                                .frame(width: 30, height: 24)
                                .background(cal.isDateInToday(plan.dayDate) ? VPROColor.red : VPROColor.blue)
                                .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.5))

                            Text(plan.dishTitle)
                                .font(VPROFont.body(14, weight: .bold))
                                .foregroundStyle(VPROColor.ink)
                                .lineLimit(1)

                            Spacer()

                            Text(plan.chefName.uppercased())
                                .font(VPROFont.mono(10, weight: .bold))
                                .foregroundStyle(VPROColor.ink.opacity(0.75))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(VPROColor.yellow.opacity(0.5))
                                .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1))
                        }
                    }
                }
            }
        }
        .padding(12)
        .vproCard(fill: VPROColor.card, shadowOffset: 4)
    }

    // MARK: - Category Filter Row

    private var categoryFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterPill(title: "ALLES (\(notes.count))", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(NoteCategory.allCases) { category in
                    filterPill(title: category.rawValue.uppercased(), isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func filterPill(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            VPROHaptics.tap()
            withAnimation(.easeOut(duration: 0.15)) { action() }
        } label: {
            Text(title)
                .font(VPROFont.mono(11, weight: .black))
                .foregroundStyle(isSelected ? VPROColor.creamInk : VPROColor.ink)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(isSelected ? VPROColor.ink : VPROColor.card)
                .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sticky Notes Wall

    private var stickyNotesWall: some View {
        LazyVGrid(columns: gridColumns, spacing: 14) {
            ForEach(filteredNotes) { note in
                let bgColor = Color(hex: note.colorHex)
                let inkColor = VPROColor.contrastingInk(forHex: note.colorHex)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(note.category.stampLabel)
                            .font(VPROFont.mono(9.5, weight: .black))
                            .foregroundStyle(VPROColor.creamInk)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(VPROColor.darkInk)
                        Spacer()
                        Button {
                            VPROHaptics.success()
                            note.isDone.toggle()
                            try? modelContext.save()
                        } label: {
                            Image(systemName: note.isDone ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(inkColor)
                        }
                        .buttonStyle(.plain)
                    }

                    Text(note.title)
                        .font(VPROFont.headline(16))
                        .foregroundStyle(inkColor)
                        .strikethrough(note.isDone, color: inkColor)

                    if !note.body.isEmpty {
                        Text(note.body)
                            .font(VPROFont.body(12.5))
                            .foregroundStyle(inkColor.opacity(0.88))
                            .lineLimit(4)
                    }

                    Spacer(minLength: 4)

                    HStack {
                        Text("— \(note.authorName.uppercased())")
                            .font(VPROFont.mono(9.5, weight: .bold))
                            .foregroundStyle(inkColor.opacity(0.8))
                        Spacer()
                        Button {
                            VPROHaptics.tap()
                            modelContext.delete(note)
                            try? modelContext.save()
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(inkColor.opacity(0.75))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(11)
                .frame(minHeight: 158, alignment: .topLeading)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(VPROColor.ink)
                            .offset(x: 3.5, y: 3.5)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(bgColor)
                        RoundedRectangle(cornerRadius: 3)
                            .strokeBorder(VPROColor.ink, lineWidth: 2.2)
                    }
                )
                .opacity(note.isDone ? 0.55 : 1.0)
                .rotationEffect(.degrees(note.tiltDegrees))
            }
        }
        .padding(.top, 4)
    }

    // MARK: - New Note Sheet

    private var newNoteSheet: some View {
        NavigationStack {
            ZStack {
                VPROPaperBackground()
                VStack(alignment: .leading, spacing: 14) {
                    Text("BRIEFJE OP HET PRIKBORD")
                        .font(VPROFont.masthead(24))
                        .foregroundStyle(VPROColor.ink)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("KOP")
                            .font(VPROFont.mono(11, weight: .black))
                        TextField("Bijv. Sporttas klaarzetten", text: $newTitle)
                            .padding(10)
                            .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("TOELICHTING")
                            .font(VPROFont.mono(11, weight: .black))
                        TextField("Details, lijstje of telefoonnummer...", text: $newBody, axis: .vertical)
                            .lineLimit(3...5)
                            .padding(10)
                            .vproCard(fill: VPROColor.card, shadowOffset: 2.5)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("SOORT BRIEFJE")
                            .font(VPROFont.mono(11, weight: .black))
                        HStack(spacing: 6) {
                            ForEach(NoteCategory.allCases) { cat in
                                let active = newCategory == cat
                                Button(cat.stampLabel) {
                                    VPROHaptics.tap()
                                    newCategory = cat
                                }
                                .font(VPROFont.mono(10, weight: .black))
                                .foregroundStyle(active ? VPROColor.creamInk : VPROColor.ink)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 7)
                                .background(active ? Color(hex: cat.defaultColorHex) : VPROColor.card)
                                .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("VAN WIE?")
                            .font(VPROFont.mono(11, weight: .black))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(members) { member in
                                    let active = newAuthor == member.name
                                    Button(member.name.uppercased()) {
                                        VPROHaptics.tap()
                                        newAuthor = member.name
                                    }
                                    .font(VPROFont.mono(11, weight: .black))
                                    .foregroundStyle(active ? VPROColor.creamInk : VPROColor.ink)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(active ? VPROColor.blue : VPROColor.card)
                                    .overlay(Rectangle().stroke(VPROColor.ink, lineWidth: 1.8))
                                }
                            }
                        }
                    }

                    Spacer()

                    Button {
                        let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        let tilts: [Double] = [-1.8, -0.9, 1.1, 1.7]
                        let note = BulletinNote(
                            title: trimmed,
                            body: newBody.trimmingCharacters(in: .whitespacesAndNewlines),
                            category: newCategory,
                            authorName: newAuthor,
                            tiltDegrees: tilts[notes.count % tilts.count]
                        )
                        modelContext.insert(note)
                        try? modelContext.save()
                        newTitle = ""
                        newBody = ""
                        VPROHaptics.success()
                        showNewNoteSheet = false
                    } label: {
                        Text("OP PRIKBORD PRIKKEN")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(VPROButtonStyle(fill: VPROColor.red, foreground: VPROColor.creamInk))
                    .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(18)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuleer") { showNewNoteSheet = false }
                }
            }
        }
        .presentationDetents([.large])
    }
}
