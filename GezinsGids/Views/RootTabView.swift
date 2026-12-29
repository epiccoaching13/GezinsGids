import SwiftData
import SwiftUI

enum GezinsTab: String, CaseIterable, Identifiable {
    case spoorboekje = "GIDS"
    case maandblad = "MAAND"
    case prikbord = "PRIKBORD"
    case redactie = "REDACTIE"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .spoorboekje: return "tv.inset.filled"
        case .maandblad: return "calendar"
        case .prikbord: return "pin.square.fill"
        case .redactie: return "person.3.fill"
        }
    }

    var activeColor: Color {
        switch self {
        case .spoorboekje: return VPROColor.red
        case .maandblad: return VPROColor.blue
        case .prikbord: return VPROColor.yellow
        case .redactie: return VPROColor.teal
        }
    }
}

/// Hoofdnavigatie met op maat gemaakte VPRO 80s/90s-omroepbalk en zwevende '+' stempelknop.
struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var selectedTab: GezinsTab = .spoorboekje
    @State private var selectedDate: Date = Date()
    @State private var selectedMemberIDs: Set<UUID> = []

    @State private var showCreateSheet = false
    @State private var createDefaultDate: Date = Date()
    @State private var inspectedEvent: CalendarEvent?
    @State private var editingEvent: CalendarEvent?

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .spoorboekje:
                    SpoorboekjeView(
                        selectedDate: $selectedDate,
                        selectedMemberIDs: $selectedMemberIDs,
                        onAddEvent: openCreate(for:),
                        onSelectEvent: { inspectedEvent = $0 }
                    )
                case .maandblad:
                    MaandbladView(
                        selectedDate: $selectedDate,
                        selectedMemberIDs: $selectedMemberIDs,
                        onAddEvent: openCreate(for:),
                        onSelectEvent: { inspectedEvent = $0 }
                    )
                case .prikbord:
                    PrikbordView()
                case .redactie:
                    GezinView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if selectedTab == .spoorboekje || selectedTab == .maandblad {
                        Button {
                            VPROHaptics.stamp()
                            openCreate(for: selectedDate)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .black))
                                Text("AFSPRAAK")
                                    .font(VPROFont.headline(15))
                            }
                        }
                        .buttonStyle(VPROButtonStyle(fill: VPROColor.red, foreground: VPROColor.creamInk))
                        .padding(.trailing, 18)
                        .padding(.bottom, 12)
                    }
                }

                vproTabBar
            }
        }
        .onAppear {
            SampleDataSeeder.seedIfNeeded(context: modelContext)
        }
        .sheet(isPresented: $showCreateSheet) {
            EventEditorSheet(existingEvent: nil, defaultDate: createDefaultDate)
        }
        .sheet(item: $inspectedEvent) { event in
            EventDetailSheet(event: event) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    editingEvent = event
                }
            }
        }
        .sheet(item: $editingEvent) { event in
            EventEditorSheet(existingEvent: event, defaultDate: event.startDate)
        }
    }

    private var vproTabBar: some View {
        HStack(spacing: 6) {
            ForEach(GezinsTab.allCases) { tab in
                let isSelected = selectedTab == tab
                let fg: Color = {
                    guard isSelected else { return VPROColor.creamInk.opacity(0.75) }
                    return tab == .prikbord ? VPROColor.darkInk : VPROColor.creamInk
                }()

                Button {
                    VPROHaptics.tap()
                    selectedTab = tab
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 17, weight: .black))
                        Text(tab.rawValue)
                            .font(VPROFont.mono(9.5, weight: .black))
                    }
                    .foregroundStyle(fg)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? tab.activeColor : Color.clear)
                    .overlay(
                        Rectangle()
                            .stroke(isSelected ? VPROColor.creamInk : Color.clear, lineWidth: 1.8)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background(VPROColor.teletekstBlack)
        .overlay(
            Rectangle()
                .fill(VPROColor.yellow)
                .frame(height: 3),
            alignment: .top
        )
    }

    private func openCreate(for date: Date) {
        createDefaultDate = date
        showCreateSheet = true
    }
}
