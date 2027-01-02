import Foundation
import SwiftData

/// Vult de GezinsGids bij eerste start met een realistische Nederlandse gezinsweek
/// ("Familie De Vries") zodat de app direct tot leven komt.
enum SampleDataSeeder {
    static func seedIfNeeded(context: ModelContext, referenceDate: Date = Date()) {
        let memberDescriptor = FetchDescriptor<FamilyMember>()
        let existingMembers = (try? context.fetch(memberDescriptor)) ?? []
        guard existingMembers.isEmpty else { return }

        let papa = FamilyMember(
            name: "Bram",
            role: "Papa • 49 jaar",
            channelCode: "KAN. 01",
            colorHex: "#1A47B8",
            avatarAssetName: "AvatarPapa",
            motto: "Koffie & bakfiets-logistiek",
            sortOrder: 0
        )
        let mama = FamilyMember(
            name: "Yvette",
            role: "Mama • 43 jaar",
            channelCode: "KAN. 02",
            colorHex: "#F5C400",
            avatarAssetName: "AvatarMama",
            motto: "Hoofdredactie & weekplanning",
            sortOrder: 1
        )
        let pim = FamilyMember(
            name: "Pim",
            role: "10 jaar",
            channelCode: "KAN. 03",
            colorHex: "#009B8A",
            avatarAssetName: "AvatarPim",
            motto: "Handbal, stripboeken & gitaar",
            sortOrder: 2
        )
        let fien = FamilyMember(
            name: "Fien",
            role: "7 jaar",
            channelCode: "KAN. 04",
            colorHex: "#D91E78",
            avatarAssetName: "AvatarFien",
            motto: "Tekenen, zwemles & Villa Achterwerk",
            sortOrder: 3
        )

        [papa, mama, pim, fien].forEach { context.insert($0) }

        let cal = Calendar.dutchMondayFirst
        let today = cal.startOfDay(for: referenceDate)

        func makeDate(dayOffset: Int, hour: Int, minute: Int = 0) -> Date {
            let day = cal.date(byAdding: .day, value: dayOffset, to: today) ?? today
            return cal.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
        }

        let sampleEvents: [CalendarEvent] = [
            // Vandaag
            CalendarEvent(
                title: "School & bakfiets-rit",
                startDate: makeDate(dayOffset: 0, hour: 8, minute: 15),
                endDate: makeDate(dayOffset: 0, hour: 8, minute: 45),
                location: "OBS De Klimop",
                notes: "Fien's gymtas en fruitbakje niet vergeten!",
                category: .schoolWerk,
                recurrence: .weekly,
                memberIDs: [papa.id, pim.id, fien.id],
                isHighlighted: false
            ),
            CalendarEvent(
                title: "Tandarts halfjaarlijkse controle",
                startDate: makeDate(dayOffset: 0, hour: 14, minute: 30),
                endDate: makeDate(dayOffset: 0, hour: 15, minute: 15),
                location: "Tandartspraktijk Maliebaan",
                notes: "Verzekeringspasje mee",
                category: .zorg,
                recurrence: .none,
                memberIDs: [mama.id, fien.id],
                isHighlighted: true
            ),
            CalendarEvent(
                title: "Handbaltraining D1",
                startDate: makeDate(dayOffset: 0, hour: 16, minute: 45),
                endDate: makeDate(dayOffset: 0, hour: 18, minute: 0),
                location: "Sporthal Galgenwaard",
                notes: "Zaalschoenen, harsvrije handbal en bidon in de tas. Papa rijdt terug.",
                category: .sport,
                recurrence: .weekly,
                memberIDs: [pim.id, papa.id],
                isHighlighted: false
            ),
            CalendarEvent(
                title: "Gezins-filmavond & pannenkoeken",
                startDate: makeDate(dayOffset: 0, hour: 19, minute: 15),
                endDate: makeDate(dayOffset: 0, hour: 21, minute: 0),
                location: "Woonkamer",
                notes: "Stroop, poedersuiker en een klassieke VPRO-jeugdfilm op de buis!",
                category: .feest,
                recurrence: .none,
                memberIDs: [],
                isHighlighted: true
            ),

            // Morgen
            CalendarEvent(
                title: "Fitness & krachttraining",
                startDate: makeDate(dayOffset: 1, hour: 7, minute: 30),
                endDate: makeDate(dayOffset: 1, hour: 8, minute: 30),
                location: "Sportschool De Fabriek",
                notes: "Kettlebell-circuit & core-training. Handdoek en bidon mee.",
                category: .sport,
                recurrence: .weekly,
                memberIDs: [mama.id, papa.id],
                isHighlighted: false
            ),
            CalendarEvent(
                title: "Gitaarles bij Meester Koen",
                startDate: makeDate(dayOffset: 1, hour: 15, minute: 30),
                endDate: makeDate(dayOffset: 1, hour: 16, minute: 15),
                location: "Muziekschool Centrum",
                notes: "Nieuwe akkoorden oefenen uit map 2.",
                category: .schoolWerk,
                recurrence: .weekly,
                memberIDs: [pim.id]
            ),
            CalendarEvent(
                title: "Weekboodschappen & markt",
                startDate: makeDate(dayOffset: 1, hour: 17, minute: 0),
                endDate: makeDate(dayOffset: 1, hour: 18, minute: 0),
                location: "Vredenburg / Albert Heijn",
                notes: "Zie boodschappenbriefje op het Prikbord.",
                category: .huishouden,
                recurrence: .weekly,
                memberIDs: [mama.id]
            ),

            // Overmorgen
            CalendarEvent(
                title: "Zwemles Diploma B",
                startDate: makeDate(dayOffset: 2, hour: 16, minute: 0),
                endDate: makeDate(dayOffset: 2, hour: 17, minute: 0),
                location: "Zwembad De Krommerijn",
                notes: "Met kleren zwemmen deze week!",
                category: .sport,
                recurrence: .weekly,
                memberIDs: [fien.id, mama.id],
                isHighlighted: true
            ),
            CalendarEvent(
                title: "Bram borrel met oud-collega's",
                startDate: makeDate(dayOffset: 2, hour: 20, minute: 0),
                endDate: makeDate(dayOffset: 2, hour: 22, minute: 30),
                location: "Café België",
                notes: "Met de fiets, rond half elf thuis.",
                category: .feest,
                recurrence: .none,
                memberIDs: [papa.id]
            ),

            // +3 dagen
            CalendarEvent(
                title: "Oma & Opa komen eten!",
                startDate: makeDate(dayOffset: 3, hour: 17, minute: 30),
                endDate: makeDate(dayOffset: 3, hour: 21, minute: 0),
                location: "Thuis",
                notes: "Fien wil haar nieuwe schilderij laten zien.",
                category: .eten,
                recurrence: .none,
                memberIDs: [],
                isHighlighted: true
            ),

            // +4 dagen
            CalendarEvent(
                title: "Knutselclub Villa Achterwerk-stijl",
                startDate: makeDate(dayOffset: 4, hour: 14, minute: 0),
                endDate: makeDate(dayOffset: 4, hour: 16, minute: 0),
                location: "Keukentafel",
                notes: "Karton, scharen, oude tijdschriften en lijm klaarzetten.",
                category: .gezin,
                recurrence: .none,
                memberIDs: [fien.id, pim.id, mama.id]
            ),

            // +5 dagen
            CalendarEvent(
                title: "Handbalwedstrijd uit tegen Hellas",
                startDate: makeDate(dayOffset: 5, hour: 9, minute: 30),
                endDate: makeDate(dayOffset: 5, hour: 11, minute: 15),
                location: "Sporthal Nieuw Welgelegen",
                notes: "Verzamelen 09:00 bij de sporthal. Papa heeft rijbeurt!",
                category: .sport,
                recurrence: .none,
                memberIDs: [pim.id, papa.id],
                isHighlighted: true
            ),
            CalendarEvent(
                title: "Verjaardag Tante Mieke",
                startDate: makeDate(dayOffset: 5, hour: 14, minute: 30),
                endDate: makeDate(dayOffset: 5, hour: 18, minute: 0),
                location: "Amersfoort",
                notes: "Cadeautje ligt bovenop de boekenkast.",
                category: .feest,
                recurrence: .none,
                memberIDs: []
            )
        ]

        sampleEvents.forEach { context.insert($0) }

        // Weekmenu ("Wat eten we?")
        let dishes: [(Int, String, String, String)] = [
            (0, "Pannenkoeken met appel & spek", "Bram", "Met echte schenkstroop!"),
            (1, "Stamppot boerenkool met rookworst", "Yvette", "Vegetarische worst voor Fien"),
            (2, "Pasta pesto met geroosterde tomaatjes", "Bram", "Snel klaar na zwemles"),
            (3, "Huisgemaakte lasagne voor Oma & Opa", "Yvette", "Grote ovenschaal + salade"),
            (4, "Frietjes & appelmoes-vrijdag", "Hele Gezin", "Tafel dekken door Pim & Fien"),
            (5, "Pompoensoep met vers zuurdesembrood", "Bram", "Lekker warm na de sporthal"),
            (6, "Zondagse pannenkoekentaart of kliekjes", "Yvette", "Koelkast leegmaken")
        ]

        for (offset, dish, chef, note) in dishes {
            if let d = cal.date(byAdding: .day, value: offset, to: today) {
                context.insert(DinnerPlan(dayDate: d, dishTitle: dish, chefName: chef, notes: note))
            }
        }

        // Prikbord-briefjes
        let notes: [BulletinNote] = [
            BulletinNote(
                title: "Zwemspullen & kleding voor Diploma B",
                body: "Lange broek, T-shirt met lange mouwen en waterschoentjes klaarleggen in de gang.",
                category: .belangrijk,
                authorName: "Yvette",
                colorHex: "#E52D27",
                tiltDegrees: -1.6
            ),
            BulletinNote(
                title: "Boodschappen AH & markt",
                body: "Havermelk, pannenkoekenmix, boerenkool, 2 kilo appels, stroop, toiletpapier, pindakaas.",
                category: .boodschap,
                authorName: "Bram",
                colorHex: "#F5C400",
                tiltDegrees: 1.4
            ),
            BulletinNote(
                title: "Fietsband van Pim oppompen",
                body: "Achterband staat zacht — voor de training van vanmiddag even checken!",
                category: .klusje,
                authorName: "Pim",
                colorHex: "#009B8A",
                tiltDegrees: -0.9
            ),
            BulletinNote(
                title: "Oppas-telefoonnummer: Eva (06-4829...)",
                body: "Vrijdagavond kan Eva vanaf 19:00 oppassen als we naar de film willen.",
                category: .memo,
                authorName: "Yvette",
                colorHex: "#FCF9F0",
                tiltDegrees: 1.8
            )
        ]

        notes.forEach { context.insert($0) }
        try? context.save()
    }
}
