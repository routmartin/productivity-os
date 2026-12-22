import SwiftUI

/// Mood of the planner buddy shown in the Schedule header (spec: ios-schedule-planner-buddy.md, AC-003).
public enum PlannerBuddyMood: String, Equatable, Sendable {
    case happy
    case proud
    case sleepy

    /// Picks the mood from today's steps on the selected Schedule tab.
    /// Anchors (wake / bedtime) are milestones, not steps, so they are ignored.
    public static func mood(for nodes: [ScheduleNode], tab: ScheduleTab) -> PlannerBuddyMood {
        let steps = nodes.filter { node in
            guard node.type != .anchor else { return false }
            switch tab {
            case .routine: return node.phase != .deepFocus
            case .deepWork: return node.phase == .deepFocus
            }
        }
        if steps.isEmpty { return .sleepy }
        if steps.allSatisfy({ $0.completed ?? false }) { return .proud }
        return .happy
    }

    public var accessibilityLabel: String {
        switch self {
        case .happy: return "Planner buddy, keep going"
        case .proud: return "Planner buddy, all steps done"
        case .sleepy: return "Planner buddy, nothing scheduled yet"
        }
    }
}

/// Hand-drawn calendar character from the "Happy Planner" app icon, drawn as vectors.
/// Coordinates are in the icon's 1024pt artwork space; the view crops to the character.
public struct SchedulePlannerBuddyView: View {
    public var mood: PlannerBuddyMood
    @Environment(\.colorScheme) private var colorScheme

    public init(mood: PlannerBuddyMood = .happy) {
        self.mood = mood
    }

    // Artwork crop (x, y, width, height) inside the 1024 space.
    private static let crop = CGRect(x: 260, y: 160, width: 680, height: 700)

    private static let ink = Color(hex: "141413")
    private static let page = Color.white
    private static let ring = Color(hex: "FAF9F5")
    private static let clay = Color(hex: "D97757")

    public var body: some View {
        Canvas { context, size in
            let crop = Self.crop
            let scale = min(size.width / crop.width, size.height / crop.height)
            context.translateBy(
                x: (size.width - crop.width * scale) / 2,
                y: (size.height - crop.height * scale) / 2
            )
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -crop.minX, y: -crop.minY)

            drawCharacter(in: context)
            drawExtras(in: context)
        }
        .aspectRatio(Self.crop.width / Self.crop.height, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(mood.accessibilityLabel)
    }

    // MARK: - Drawing

    private func drawCharacter(in base: GraphicsContext) {
        var ctx = base
        // The page is tilted slightly, like the app icon.
        ctx.translateBy(x: 512, y: 560)
        ctx.rotate(by: .degrees(-6))
        ctx.translateBy(x: -512, y: -560)

        let body = Self.bodyPath
        ctx.fill(body, with: .color(Self.page))
        ctx.fill(Self.bandPath, with: .color(Self.ink))
        ctx.stroke(body, with: .color(Self.ink), style: StrokeStyle(lineWidth: 18, lineJoin: .round))

        for ringRect in [CGRect(x: 398, y: 284, width: 38, height: 104), CGRect(x: 592, y: 282, width: 38, height: 104)] {
            let ring = Path(roundedRect: ringRect, cornerRadius: 19)
            ctx.fill(ring, with: .color(Self.ring))
            ctx.stroke(ring, with: .color(Self.ink), lineWidth: 16)
        }

        // Shine mark
        var shine = ctx
        shine.translateBy(x: 342, y: 512)
        shine.rotate(by: .degrees(8))
        shine.stroke(Path(ellipseIn: CGRect(x: -12, y: -30, width: 24, height: 60)), with: .color(Self.ink), lineWidth: 9)

        // Cheeks
        ctx.fill(Path(ellipseIn: CGRect(x: 386, y: 611, width: 48, height: 26)), with: .color(Self.clay.opacity(0.85)))
        ctx.fill(Path(ellipseIn: CGRect(x: 600, y: 611, width: 48, height: 26)), with: .color(Self.clay.opacity(0.85)))

        if mood == .sleepy {
            var eyes = Path()
            eyes.move(to: CGPoint(x: 432, y: 572))
            eyes.addQuadCurve(to: CGPoint(x: 472, y: 572), control: CGPoint(x: 452, y: 590))
            eyes.move(to: CGPoint(x: 562, y: 572))
            eyes.addQuadCurve(to: CGPoint(x: 602, y: 572), control: CGPoint(x: 582, y: 590))
            ctx.stroke(eyes, with: .color(Self.ink), style: StrokeStyle(lineWidth: 14, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 502, y: 628, width: 32, height: 24)), with: .color(Self.ink))
        } else {
            ctx.fill(Path(ellipseIn: CGRect(x: 435, y: 541, width: 34, height: 54)), with: .color(Self.ink))
            ctx.fill(Path(ellipseIn: CGRect(x: 565, y: 541, width: 34, height: 54)), with: .color(Self.ink))
            let mouth = Self.smilePath
            ctx.fill(mouth, with: .color(Self.ink))
            ctx.stroke(mouth, with: .color(Self.ink), style: StrokeStyle(lineWidth: 8, lineJoin: .round))
        }
    }

    private func drawExtras(in ctx: GraphicsContext) {
        // Burst lines and "z z" sit on the screen background, so they follow the colour scheme.
        let lineColor = colorScheme == .dark ? Self.ring : Self.ink

        switch mood {
        case .happy:
            break
        case .proud:
            var rays = Path()
            rays.move(to: CGPoint(x: 792, y: 236)); rays.addLine(to: CGPoint(x: 816, y: 190))
            rays.move(to: CGPoint(x: 842, y: 292)); rays.addLine(to: CGPoint(x: 890, y: 262))
            rays.move(to: CGPoint(x: 862, y: 366)); rays.addLine(to: CGPoint(x: 914, y: 360))
            ctx.stroke(rays, with: .color(lineColor), style: StrokeStyle(lineWidth: 16, lineCap: .round))

            let badge = Path(ellipseIn: CGRect(x: 646, y: 652, width: 192, height: 192))
            ctx.fill(badge, with: .color(Self.page))
            ctx.stroke(badge, with: .color(Self.ink), lineWidth: 18)

            var check = Path()
            check.move(to: CGPoint(x: 694, y: 750))
            check.addLine(to: CGPoint(x: 728, y: 784))
            check.addLine(to: CGPoint(x: 792, y: 712))
            ctx.stroke(check, with: .color(Self.clay), style: StrokeStyle(lineWidth: 28, lineCap: .round, lineJoin: .round))
        case .sleepy:
            var zz = Path()
            zz.move(to: CGPoint(x: 770, y: 250)); zz.addLine(to: CGPoint(x: 820, y: 250))
            zz.addLine(to: CGPoint(x: 770, y: 300)); zz.addLine(to: CGPoint(x: 820, y: 300))
            zz.move(to: CGPoint(x: 840, y: 180)); zz.addLine(to: CGPoint(x: 872, y: 180))
            zz.addLine(to: CGPoint(x: 840, y: 212)); zz.addLine(to: CGPoint(x: 872, y: 212))
            ctx.stroke(zz, with: .color(lineColor), style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round))
        }
    }

    // MARK: - Paths (1024 artwork space)

    private static let bodyPath: Path = {
        var p = Path()
        p.move(to: CGPoint(x: 330, y: 352))
        p.addCurve(to: CGPoint(x: 700, y: 350), control1: CGPoint(x: 420, y: 338), control2: CGPoint(x: 600, y: 336))
        p.addCurve(to: CGPoint(x: 731, y: 395), control1: CGPoint(x: 722, y: 354), control2: CGPoint(x: 731, y: 372))
        p.addCurve(to: CGPoint(x: 725, y: 735), control1: CGPoint(x: 735, y: 520), control2: CGPoint(x: 733, y: 640))
        p.addCurve(to: CGPoint(x: 684, y: 773), control1: CGPoint(x: 723, y: 758), control2: CGPoint(x: 707, y: 771))
        p.addCurve(to: CGPoint(x: 340, y: 773), control1: CGPoint(x: 560, y: 781), control2: CGPoint(x: 450, y: 781))
        p.addCurve(to: CGPoint(x: 300, y: 733), control1: CGPoint(x: 316, y: 771), control2: CGPoint(x: 302, y: 757))
        p.addCurve(to: CGPoint(x: 304, y: 380), control1: CGPoint(x: 294, y: 620), control2: CGPoint(x: 296, y: 500))
        p.addCurve(to: CGPoint(x: 330, y: 352), control1: CGPoint(x: 306, y: 362), control2: CGPoint(x: 314, y: 354))
        p.closeSubpath()
        return p
    }()

    private static let bandPath: Path = {
        var p = Path()
        p.move(to: CGPoint(x: 330, y: 352))
        p.addCurve(to: CGPoint(x: 700, y: 350), control1: CGPoint(x: 420, y: 338), control2: CGPoint(x: 600, y: 336))
        p.addCurve(to: CGPoint(x: 731, y: 395), control1: CGPoint(x: 722, y: 354), control2: CGPoint(x: 731, y: 372))
        p.addLine(to: CGPoint(x: 732, y: 446))
        p.addCurve(to: CGPoint(x: 302, y: 446), control1: CGPoint(x: 600, y: 454), control2: CGPoint(x: 430, y: 454))
        p.addLine(to: CGPoint(x: 304, y: 380))
        p.addCurve(to: CGPoint(x: 330, y: 352), control1: CGPoint(x: 306, y: 362), control2: CGPoint(x: 314, y: 354))
        p.closeSubpath()
        return p
    }()

    private static let smilePath: Path = {
        var p = Path()
        p.move(to: CGPoint(x: 472, y: 618))
        p.addCurve(to: CGPoint(x: 564, y: 618), control1: CGPoint(x: 488, y: 668), control2: CGPoint(x: 548, y: 670))
        p.addCurve(to: CGPoint(x: 472, y: 618), control1: CGPoint(x: 536, y: 628), control2: CGPoint(x: 500, y: 628))
        p.closeSubpath()
        return p
    }()
}

#Preview("Planner buddy moods") {
    HStack(spacing: 24) {
        SchedulePlannerBuddyView(mood: .happy).frame(width: 80, height: 80)
        SchedulePlannerBuddyView(mood: .proud).frame(width: 80, height: 80)
        SchedulePlannerBuddyView(mood: .sleepy).frame(width: 80, height: 80)
    }
    .padding()
    .background(AppColors.canvas)
}
