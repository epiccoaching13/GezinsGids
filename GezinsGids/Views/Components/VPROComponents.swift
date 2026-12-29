import SwiftUI

/// Warme ongestreken VPRO Gids-papierachtergrond met subtiel zeefdruk-halftone raster.
struct VPROPaperBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            VPROColor.paper.ignoresSafeArea()
            Canvas { context, size in
                let spacing: CGFloat = 18
                let dotColor = colorScheme == .dark
                    ? Color.white.opacity(0.05)
                    : VPROColor.darkInk.opacity(0.055)
                var y: CGFloat = 6
                var row = 0
                while y < size.height {
                    var x: CGFloat = (row % 2 == 0) ? 6 : 15
                    while x < size.width {
                        let rect = CGRect(x: x, y: y, width: 1.8, height: 1.8)
                        context.fill(Path(ellipseIn: rect), with: .color(dotColor))
                        x += spacing
                    }
                    y += spacing
                    row += 1
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

/// Klassieke Nederlandse 80s/90s TV-testbeeld-kleurenbalk.
struct VPROTestCardBar: View {
    var height: CGFloat = 8

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(VPROColor.testCardStrip.enumerated()), id: \.offset) { _, color in
                Rectangle()
                    .fill(color)
                    .overlay(
                        Rectangle()
                            .stroke(VPROColor.ink, lineWidth: 1)
                    )
            }
        }
        .frame(height: height)
        .overlay(
            Rectangle()
                .stroke(VPROColor.ink, lineWidth: 1.5)
        )
    }
}

/// Studio Dumbar / Max Kisman geïnspireerde zigzag-scheiding.
struct VPROZigZagDivider: View {
    var color: Color = VPROColor.ink
    var amplitude: CGFloat = 4
    var wavelength: CGFloat = 14

    var body: some View {
        GeometryReader { geo in
            Path { path in
                let width = geo.size.width
                let midY = geo.size.height / 2
                path.move(to: CGPoint(x: 0, y: midY))
                var x: CGFloat = 0
                var up = true
                while x < width {
                    let nextX = min(x + wavelength / 2, width)
                    let y = up ? midY - amplitude : midY + amplitude
                    path.addLine(to: CGPoint(x: nextX, y: y))
                    x = nextX
                    up.toggle()
                }
            }
            .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .square, lineJoin: .miter))
        }
        .frame(height: amplitude * 2 + 4)
    }
}

/// Gekantelde VPRO rubberstempel ("VANDAAG", "UITGELICHT!", "WK 52", "HELE GEZIN").
struct VPROStampBadge: View {
    let text: String
    var background: Color = VPROColor.red
    var foreground: Color = VPROColor.creamInk
    var rotation: Double = -2.5

    var body: some View {
        Text(text.uppercased())
            .font(VPROFont.mono(10.5, weight: .black))
            .tracking(0.8)
            .foregroundStyle(foreground)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(background)
            .overlay(
                Rectangle()
                    .stroke(VPROColor.ink, lineWidth: 1.8)
            )
            .rotationEffect(.degrees(rotation))
    }
}

/// Retro Teletekst-balk bovenin het spoorboekje: toont de eerstvolgende gezinsafspraak.
struct VPROTeletekstTicker: View {
    let nextOccurrence: ScheduledOccurrence?
    let onTap: () -> Void

    @State private var blink = false

    var body: some View {
        Button(action: {
            VPROHaptics.tap()
            onTap()
        }) {
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(VPROColor.red)
                        .frame(width: 8, height: 8)
                        .opacity(blink ? 1.0 : 0.35)
                    Text("P100")
                        .font(VPROFont.mono(11, weight: .black))
                        .foregroundStyle(VPROColor.teletekstYellow)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Color.white.opacity(0.1))

                if let next = nextOccurrence {
                    let timeStr = next.event.isAllDay
                        ? "HELE DAG"
                        : DutchDateFormatter.timeOnly.string(from: next.occurrenceStart)
                    Text("STRAKS \(timeStr)")
                        .font(VPROFont.mono(11, weight: .bold))
                        .foregroundStyle(VPROColor.teletekstCyan)
                    Text("• \(next.event.title.uppercased())")
                        .font(VPROFont.mono(11, weight: .bold))
                        .foregroundStyle(VPROColor.creamInk)
                        .lineLimit(1)
                } else {
                    Text("GEEN UITZENDINGEN GEPLAND — RUST OP DE BUIS")
                        .font(VPROFont.mono(11, weight: .bold))
                        .foregroundStyle(VPROColor.teletekstCyan)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .black))
                    .foregroundStyle(VPROColor.teletekstYellow)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(VPROColor.teletekstBlack)
            .overlay(
                Rectangle()
                    .stroke(VPROColor.ink, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                blink = true
            }
        }
    }
}

/// Portret-badge van een gezinslid met Nano Banana-illustratie in VPRO-inktkader.
struct MemberAvatarBadge: View {
    let member: FamilyMember
    var size: CGFloat = 40
    var showShadow: Bool = true
    var isSelected: Bool = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(member.avatarAssetName)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(isSelected ? VPROColor.red : VPROColor.ink, lineWidth: isSelected ? 3 : 2)
                )
                .background(
                    Group {
                        if showShadow {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(VPROColor.ink)
                                .offset(x: 2.5, y: 2.5)
                        }
                    }
                )
        }
    }
}

/// Tactiele drukknop die echt 'inzakt' in zijn eigen inkt-schaduw.
struct VPROButtonStyle: ButtonStyle {
    var fill: Color = VPROColor.red
    var foreground: Color = VPROColor.creamInk

    func makeBody(configuration: Configuration) -> some View {
        let offset: CGFloat = configuration.isPressed ? 1 : 3.5
        configuration.label
            .font(VPROFont.headline(15))
            .tracking(0.6)
            .foregroundStyle(foreground)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(VPROColor.ink)
                        .offset(x: 3.5, y: 3.5)
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(fill)
                        .offset(x: 3.5 - offset, y: 3.5 - offset)
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(VPROColor.ink, lineWidth: 2.2)
                        .offset(x: 3.5 - offset, y: 3.5 - offset)
                }
            )
            .offset(x: configuration.isPressed ? 2 : 0, y: configuration.isPressed ? 2 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}
