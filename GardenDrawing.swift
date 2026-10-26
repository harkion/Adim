import SwiftUI

/// Original scalable orchid artwork shared by the app and widget.
struct OrchidDrawing: View, Animatable {
    let phase: GardenPhase
    var growth: CGFloat = 1
    var previousPhase: GardenPhase? = nil
    var animatableData: CGFloat { get { growth } set { growth = newValue } }
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 200, size.height / 240)
            context.translateBy(x: (size.width - 200 * scale) / 2, y: (size.height - 240 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            let green = Color(red: 0.15, green: 0.37, blue: 0.29)
            context.fill(Path(ellipseIn: CGRect(x: 51, y: 220, width: 98, height: 11)), with: .color(green.opacity(0.10)))
            if phase.rawValue >= GardenPhase.stem.rawValue {
                var stem = Path(); stem.move(to: CGPoint(x: 100, y: 187))
                stem.addCurve(to: CGPoint(x: 158, y: 73), control1: CGPoint(x: 76, y: 48), control2: CGPoint(x: 115, y: 18))
                context.stroke(stem.trimmedPath(from: 0, to: (previousPhase?.rawValue ?? -1) >= GardenPhase.stem.rawValue ? 1 : growth), with: .color(green), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            if phase != .seed {
                let large = phase.rawValue >= GardenPhase.leaves.rawValue
                for side in [-1.0, 1.0] {
                    let reach = large ? 72.0 : 42.0
                    var leaf = Path(); leaf.move(to: CGPoint(x: 100, y: 186))
                    leaf.addCurve(to: CGPoint(x: 100 + side * reach, y: large ? 139 : 157), control1: CGPoint(x: 100 + side * 12, y: 124), control2: CGPoint(x: 100 + side * 68, y: 119))
                    leaf.addCurve(to: CGPoint(x: 100, y: 186), control1: CGPoint(x: 100 + side * reach, y: 164), control2: CGPoint(x: 100 + side * 38, y: 171))
                    let leafGrowth: CGFloat = (previousPhase?.rawValue ?? -1) >= phase.rawValue || (previousPhase?.rawValue ?? -1) >= GardenPhase.leaves.rawValue ? 1 : growth
                    var unfolding = context
                    unfolding.translateBy(x: 100, y: 186); unfolding.scaleBy(x: max(0.1, leafGrowth), y: max(0.1, leafGrowth)); unfolding.translateBy(x: -100, y: -186)
                    unfolding.fill(leaf, with: .linearGradient(Gradient(colors: [green, Color(red: 0.41, green: 0.57, blue: 0.38)]), startPoint: CGPoint(x: 100, y: 184), endPoint: CGPoint(x: 100 + side * reach, y: 132)))
                    if large {
                        var front = Path(); front.move(to: CGPoint(x: 100, y: 187))
                        front.addQuadCurve(to: CGPoint(x: 100 + side * 63, y: 174), control: CGPoint(x: 100 + side * 43, y: 145))
                        front.addQuadCurve(to: CGPoint(x: 100, y: 187), control: CGPoint(x: 100 + side * 29, y: 193))
                        context.fill(front, with: .color(green))
                    }
                }
            }
            if phase.rawValue >= GardenPhase.buds.rawValue {
                for (index, point) in [CGPoint(x: 105, y: 64), CGPoint(x: 142, y: 48), CGPoint(x: 164, y: 87)].enumerated() {
                    if phase == .full || (phase == .bloom && index == 0) {
                        let alreadyOpen = previousPhase == .full || (previousPhase == .bloom && index == 0)
                        let opening: CGFloat = alreadyOpen ? 1 : growth
                        var blossom = context; blossom.translateBy(x: point.x, y: point.y); blossom.scaleBy(x: opening, y: opening)
                        for angle in [-65.0, 65.0, 180.0] {
                            var petal = blossom; petal.rotate(by: .degrees(angle))
                            petal.fill(Path(ellipseIn: CGRect(x: -10, y: -26, width: 20, height: 29)), with: .color(Color(red: 0.73, green: 0.51, blue: 0.77)))
                        }
                        for x in [-23.0, 0.0] {
                            blossom.fill(Path(ellipseIn: CGRect(x: x, y: -14, width: 25, height: 27)), with: .color(Color(red: 0.88, green: 0.72, blue: 0.89)))
                        }
                        blossom.fill(Path(ellipseIn: CGRect(x: -7, y: 2, width: 14, height: 17)), with: .color(Color(red: 0.52, green: 0.22, blue: 0.53)))
                        blossom.fill(Path(ellipseIn: CGRect(x: -3, y: -1, width: 6, height: 6)), with: .color(Color(red: 0.98, green: 0.84, blue: 0.52)))
                    } else {
                        context.fill(Path(ellipseIn: CGRect(x: point.x - 6, y: point.y - 9, width: 12, height: 18)), with: .color(Color(red: 0.66, green: 0.48, blue: 0.69)))
                    }
                }
            }
            var pot = Path(); pot.move(to: CGPoint(x: 63, y: 185)); pot.addLine(to: CGPoint(x: 137, y: 185))
            pot.addLine(to: CGPoint(x: 129, y: 221)); pot.addQuadCurve(to: CGPoint(x: 71, y: 221), control: CGPoint(x: 100, y: 234)); pot.closeSubpath()
            context.fill(pot, with: .color(Color(red: 0.85, green: 0.68, blue: 0.63)))
            context.fill(Path(roundedRect: CGRect(x: 59, y: 181, width: 82, height: 10), cornerRadius: 5), with: .color(Color(red: 0.93, green: 0.79, blue: 0.73)))
            if phase == .seed {
                context.fill(Path(ellipseIn: CGRect(x: 95, y: 175 - 12 * (1 - growth), width: 10, height: 6)), with: .color(Color(red: 0.40, green: 0.28, blue: 0.20)))
            }
        }.accessibilityElement(children: .ignore).accessibilityLabel("Orkiden: \(phase.title)")
    }
}

struct SpecialFlowerDrawing: View {
    let flower: SpecialFlower
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 160, size.height / 200)
            context.translateBy(x: (size.width - 160 * scale) / 2, y: (size.height - 200 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            let green = Color(red: 0.20, green: 0.40, blue: 0.31)
            let pink = Color(red: 0.89, green: 0.48, blue: 0.58)
            let stems = flower == .lavender ? [55.0, 72, 89, 105] : [80.0]
            for x in stems {
                var stem = Path(); stem.move(to: CGPoint(x: 80, y: 156)); stem.addQuadCurve(to: CGPoint(x: x, y: 55), control: CGPoint(x: x, y: 110))
                context.stroke(stem, with: .color(green), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            for side in [-1.0, 1.0] {
                var leaf = Path(); leaf.move(to: CGPoint(x: 80, y: 151)); leaf.addQuadCurve(to: CGPoint(x: 80 + side * 40, y: 105), control: CGPoint(x: 80 + side * 35, y: 107)); leaf.addQuadCurve(to: CGPoint(x: 80, y: 151), control: CGPoint(x: 80 + side * 43, y: 140))
                context.fill(leaf, with: .color(green))
            }
            var head = context; head.translateBy(x: 80, y: 60)
            switch flower {
            case .tulip:
                var cup = Path(); cup.move(to: CGPoint(x: -27, y: -25)); cup.addQuadCurve(to: CGPoint(x: 0, y: 30), control: CGPoint(x: -35, y: 30)); cup.addQuadCurve(to: CGPoint(x: 27, y: -25), control: CGPoint(x: 35, y: 30)); cup.addLine(to: CGPoint(x: 12, y: -14)); cup.addLine(to: CGPoint(x: 0, y: -32)); cup.addLine(to: CGPoint(x: -12, y: -14)); cup.closeSubpath()
                head.fill(cup, with: .color(pink))
            case .daisy, .sunflower:
                let sunflower = flower == .sunflower
                for n in 0..<12 {
                    var petal = head; petal.rotate(by: .degrees(Double(n) * 30))
                    let shape = Path(ellipseIn: CGRect(x: -7, y: -36, width: 14, height: 27))
                    petal.fill(shape, with: .color(sunflower ? Color(red: 0.98, green: 0.72, blue: 0.20) : Color(red: 1, green: 0.97, blue: 0.87)))
                    petal.stroke(shape, with: .color(green.opacity(0.18)), lineWidth: 0.7)
                }
                head.fill(Path(ellipseIn: CGRect(x: -15, y: -15, width: 30, height: 30)), with: .color(sunflower ? Color(red: 0.38, green: 0.26, blue: 0.17) : Color(red: 0.96, green: 0.72, blue: 0.25)))
            case .lavender:
                for x in stems {
                    for n in 0..<6 {
                        let y = 36.0 + Double(n) * 8
                        context.fill(Path(ellipseIn: CGRect(x: x - 7, y: y, width: 9, height: 12)), with: .color(Color(red: 0.56, green: 0.39, blue: 0.68)))
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y + 3, width: 8, height: 11)), with: .color(Color(red: 0.70, green: 0.54, blue: 0.79)))
                    }
                }
            case .rose:
                for ring in (0..<3).reversed() {
                    for n in 0..<5 {
                        var petal = head; petal.rotate(by: .degrees(Double(n) * 72 + Double(ring) * 30))
                        let radius = Double(ring) * 6 + 9
                        petal.fill(Path(ellipseIn: CGRect(x: -radius, y: -radius - 7, width: radius * 2, height: radius * 1.6)), with: .color(ring == 1 ? Color(red: 0.98, green: 0.68, blue: 0.72) : pink))
                    }
                }
            }
            var pot = Path(); pot.move(to: CGPoint(x: 50, y: 153)); pot.addLine(to: CGPoint(x: 110, y: 153)); pot.addLine(to: CGPoint(x: 103, y: 187)); pot.addQuadCurve(to: CGPoint(x: 57, y: 187), control: CGPoint(x: 80, y: 197)); pot.closeSubpath()
            context.fill(pot, with: .color(Color(red: 0.85, green: 0.68, blue: 0.63)))
            context.fill(Path(roundedRect: CGRect(x: 47, y: 150, width: 66, height: 9), cornerRadius: 4), with: .color(Color(red: 0.93, green: 0.79, blue: 0.73)))
        }.accessibilityElement(children: .ignore).accessibilityLabel(flower.title)
    }
}
