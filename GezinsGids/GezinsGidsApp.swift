import SwiftData
import SwiftUI

/// GezinsGids — Native iPhone Gezinskalender in jaren 80/90 VPRO-stijl.
@main
struct GezinsGidsApp: App {
    @AppStorage("vproAppearanceMode") private var appearanceRaw: String = VPROAppearanceMode.paper.rawValue

    private var appearanceMode: VPROAppearanceMode {
        VPROAppearanceMode(rawValue: appearanceRaw) ?? .paper
    }

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            FamilyMember.self,
            CalendarEvent.self,
            BulletinNote.self,
            DinnerPlan.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Kon SwiftData ModelContainer niet aanmaken: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.locale, Locale(identifier: "nl_NL"))
                .preferredColorScheme(appearanceMode.colorScheme)
        }
        .modelContainer(sharedModelContainer)
    }
}
