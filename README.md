# GezinsGids — Native iPhone Gezinskalender (VPRO 80s/90s-stijl)

<p align="center">
  <img src="docs/appicon.png" alt="GezinsGids App Icon" width="120" />
</p>

Een complete, native iOS-app (**SwiftUI + SwiftData + EventKit + UserNotifications + WidgetKit**) vormgegeven in de eigenzinnige Nederlandse **jaren 80/90 VPRO Gids- en Villa Achterwerk-stijl** (geïnspireerd op Wim Crouwel, Studio Dumbar, Piet Schreuders, Max Kisman en Joost Swarte).

![GezinsGids Overzicht: Spoorboekje, Maandblad, Prikbord en Teletekst Nacht](docs/overview.png)

## Belangrijkste functies
- **Spoorboekje (Gids-tab)**: Dag- en weekoverzicht (maandag t/m zondag, Nederlands ISO-weeknummer) met een knipperende retro **Teletekst-tikker (`P100`)**, wisselbare omslagbanner (**Studio Dumbar zeefdruk** & **Joost Swarte klare lijn**), kanaalfilters per gezinslid en een geïntegreerde **"Wat eten we?"**-balk.
- **Maandblad**: Poster-stijl Nederlands maandoverzicht met zondagen in VPRO Signaalrood, kanaalstippen per gezinslid en direct overzicht van de gekozen dag.
- **Prikbord**: Villa Achterwerk-geïnspireerd prikbord met gekantelde briefjes (boodschappen, klusjes, memo's, *Let op!*), afvinkfunctie en het complete weekmenu.
- **Redactie (Gezin & Instellingen)**: Gezinsleden als eigen "omroepkanalen" (`KAN. 01` t/m `KAN. 04`) beheren, wisselen tussen **Gids Papier (Licht)** en **Teletekst Nacht (Donker)**, één-tik synchronisatie met **Apple Agenda (`EventKit`)** en lokale **iPhone-meldingen**.
- **Home Screen Widget (`GezinsGidsWidget`)**: Klaar-voor-gebruik WidgetKit-extensie voor klein en medium formaat.

## Openen en draaien in Xcode (macOS)
1. Clone deze repository op je Mac:
   ```bash
   git clone https://github.com/epiccoaching13/GezinsGids.git
   cd GezinsGids
   ```
2. Open **`GezinsGids.xcodeproj`** in **Xcode 15 of 16** (iOS 17+ SDK).
3. Kies een iPhone Simulator (bijv. *iPhone 16 Pro*) of sluit je eigen iPhone aan (stel onder *Signing & Capabilities* je Apple ID/Team in).
4. Druk op **`⌘R`** om te bouwen en starten!
5. *(Optioneel)* Wil je ook direct het WidgetKit-target meegenereren? Installeer [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) en draai `xcodegen generate`.

## Assets (`GezinsGids/Assets.xcassets`)
- `AppIcon` (1024×1024 RGB PNG — modernistisch 4-kwadrant raster met TV-testbeeldcirkel)
- `HeroBanner` (Studio Dumbar zeefdruk) & `HeroBannerKlareLijn` (Joost Swarte klare lijn)
- `AvatarPapa` (Bram 49), `AvatarMama` (Yvette 43), `AvatarPim` (Pim 10), `AvatarFien` (Fien 7) — op maat met Nano Banana
- `VignetteKoken`, `VignetteSport` (Handbal & Fitness), `VignetteFeest`, `VignetteRustdag` — allemaal met Nano Banana
- 10 adaptieve VPRO-kleurensets voor zowel **Gids Papier** (Licht) als **Teletekst Nacht** (Donker)
