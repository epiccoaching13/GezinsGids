import SwiftUI
import WidgetKit

/// VPRO Spoorboekje Widget voor het iPhone-beginscherm (Klein & Medium formaat).
struct GezinsGidsEntry: TimelineEntry {
    let date: Date
    let weekNumber: Int
    let items: [WidgetBroadcastItem]
    let dinnerDish: String
}

struct WidgetBroadcastItem: Identifiable {
    let id = UUID()
    let time: String
    let title: String
    let channelColorHex: String
    let memberInitial: String
}

struct GezinsGidsProvider: TimelineProvider {
    func placeholder(in context: Context) -> GezinsGidsEntry {
        sampleEntry(for: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (GezinsGidsEntry) -> Void) {
        completion(sampleEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GezinsGidsEntry>) -> Void) {
        let now = Date()
        let entry = sampleEntry(for: now)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func sampleEntry(for date: Date) -> GezinsGidsEntry {
        var cal = Calendar(identifier: .iso8601)
        cal.firstWeekday = 2
        let week = cal.component(.weekOfYear, from: date)
        return GezinsGidsEntry(
            date: date,
            weekNumber: week,
            items: [
                WidgetBroadcastItem(time: "14:30", title: "Tandarts Lotte", channelColorHex: "#D91E78", memberInitial: "L"),
                WidgetBroadcastItem(time: "16:45", title: "Handbaltraining D1", channelColorHex: "#009B8A", memberInitial: "S"),
                WidgetBroadcastItem(time: "19:15", title: "Gezins-filmavond", channelColorHex: "#F26419", memberInitial: "G")
            ],
            dinnerDish: "Pannenkoeken met appel & spek"
        )
    }
}

struct GezinsGidsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: GezinsGidsEntry

    private let paper = Color(red: 0.957, green: 0.937, blue: 0.882)
    private let ink = Color(red: 0.078, green: 0.078, blue: 0.078)
    private let red = Color(red: 0.898, green: 0.176, blue: 0.153)
    private let yellow = Color(red: 0.961, green: 0.769, blue: 0.0)
    private let blue = Color(red: 0.102, green: 0.278, blue: 0.722)

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // VPRO Masthead + Weeknummer
            HStack {
                Text("GEZINSGIDS")
                    .font(.system(size: family == .systemSmall ? 14 : 17, weight: .black).width(.condensed))
                    .foregroundStyle(ink)
                Spacer()
                Text("WK \(entry.weekNumber)")
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundStyle(ink)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(yellow)
                    .overlay(Rectangle().stroke(ink, lineWidth: 1.4))
            }

            // Testbeeld-strip
            HStack(spacing: 0) {
                red
                blue
                yellow
                Color(red: 0.0, green: 0.608, blue: 0.541)
            }
            .frame(height: 4)
            .overlay(Rectangle().stroke(ink, lineWidth: 1))

            // Programma-items
            VStack(alignment: .leading, spacing: 4) {
                ForEach(entry.items.prefix(family == .systemSmall ? 2 : 3)) { item in
                    HStack(spacing: 6) {
                        Text(item.time)
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(ink)

                        Text(item.title)
                            .font(.system(size: 12.5, weight: .heavy).width(.condensed))
                            .foregroundStyle(ink)
                            .lineLimit(1)

                        Spacer(minLength: 0)
                    }
                }
            }

            Spacer(minLength: 0)

            if family != .systemSmall {
                HStack(spacing: 5) {
                    Text("ETEN:")
                        .font(.system(size: 9.5, weight: .black, design: .monospaced))
                        .foregroundStyle(red)
                    Text(entry.dinnerDish)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(ink)
                        .lineLimit(1)
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .containerBackground(paper, for: .widget)
    }
}

@main
struct GezinsGidsWidget: Widget {
    let kind: String = "GezinsGidsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GezinsGidsProvider()) { entry in
            GezinsGidsWidgetView(entry: entry)
        }
        .configurationDisplayName("VPRO Spoorboekje")
        .description("Bekijk het gezinsprogramma van vandaag direct op je beginscherm.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
