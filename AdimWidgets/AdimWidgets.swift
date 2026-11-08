import WidgetKit
import SwiftUI

struct StreakEntry: TimelineEntry {
    let date: Date
    let snapshot: StreakSnapshot
    var count: Int { snapshot.count(on: date) }
    var done: Bool { snapshot.practiced(on: date) }
}
struct StreakProvider: TimelineProvider {
    func placeholder(in context: Context) -> StreakEntry {
        StreakEntry(date: Date(), snapshot: StreakSnapshot(days: [StreakSnapshot.dayKey(Date())]))
    }
    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : StreakEntry(date: Date(), snapshot: .load()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let now = Date(), calendar = Calendar.current, snapshot = StreakSnapshot.load()
        // Include midnight entries so yesterday's completed goal never appears as today's.
        let dates = [now] + (1...2).compactMap { calendar.date(byAdding: .day, value: $0, to: calendar.startOfDay(for: now)) }
        completion(Timeline(entries: dates.map { StreakEntry(date: $0, snapshot: snapshot) }, policy: .after(dates.last!)))
    }
}
struct StreakWidgetView: View {
    let entry: StreakEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    // Pair every full-color foreground with its background; extensions do not inherit
    // the main app's light appearance. Tinted/Lock Screen widgets use system colors.
    private var background: Color {
        colorScheme == .dark ? Color(red: 0.08, green: 0.14, blue: 0.12) : Color(red: 0.98, green: 0.97, blue: 0.94)
    }
    private var ink: Color {
        guard renderingMode == .fullColor else { return .primary }
        return colorScheme == .dark ? Color(red: 0.96, green: 0.97, blue: 0.93) : Color(red: 0.12, green: 0.20, blue: 0.16)
    }
    private var secondaryInk: Color {
        guard renderingMode == .fullColor else { return .primary }
        return colorScheme == .dark ? Color(red: 0.74, green: 0.82, blue: 0.76) : Color(red: 0.32, green: 0.40, blue: 0.35)
    }
    private var green: Color {
        guard renderingMode == .fullColor else { return .primary }
        return colorScheme == .dark ? Color(red: 0.65, green: 0.85, blue: 0.69) : Color(red: 0.18, green: 0.38, blue: 0.29)
    }
    var body: some View {
        Group {
            switch family {
            case .accessoryInline:
                Label("\(entry.count) gün seri · " + (entry.done ? "Tamamlandı" : "Bir adım at"), systemImage: "flame.fill")
            case .accessoryCircular:
                VStack(spacing: 0) { Image(systemName: "flame.fill"); Text("\(entry.count)").font(.title2.bold()) }
                    .accessibilityLabel("\(entry.count) günlük seri")
            case .accessoryRectangular:
                VStack(alignment: .leading) {
                    Label("\(entry.count) günlük seri", systemImage: "flame.fill").font(.headline)
                    Text(entry.done ? "Bugünkü adım tamam ✓" : "Bugün bir ders tamamla").font(.caption)
                }
            case .systemSmall:
                VStack(spacing: 0) {
                    Text("\(entry.count)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                        .foregroundStyle(ink)
                    OrchidDrawing(phase: GardenProgress(totalDays: entry.snapshot.days.count).phase)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .widgetAccentable()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(entry.count) günlük seri. Orkiden: \(GardenProgress(totalDays: entry.snapshot.days.count).phase.title)")
            default:
                HStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("adım").font(.headline).foregroundStyle(green).widgetAccentable()
                        Text("\(entry.count)").font(.system(size: 44, weight: .bold, design: .rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                        Text("günlük seri").font(.subheadline.weight(.semibold))
                        Text("\(entry.snapshot.days.count) çalışma günü").font(.caption).foregroundStyle(secondaryInk)
                        Text(entry.done ? "Bugünkü adım tamam ✓" : "Bir dersle devam et").font(.caption.weight(.medium)).foregroundStyle(secondaryInk)
                    }
                    if family == .systemMedium {
                        Spacer(minLength: 0)
                        VStack(spacing: 10) {
                            OrchidDrawing(phase: GardenProgress(totalDays: entry.snapshot.days.count).phase).frame(width: 90, height: 108).widgetAccentable()
                            Text(GardenProgress(totalDays: entry.snapshot.days.count).phase.title).font(.subheadline.weight(.medium)).foregroundStyle(secondaryInk).multilineTextAlignment(.center)
                        }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).foregroundStyle(ink)
            }
        }
        .containerBackground(for: .widget) { background }
        .widgetURL(URL(string: "adim://garden"))
    }
}
@main struct AdimStreakWidget: Widget {
    let kind = "AdimStreak"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StreakProvider()) { StreakWidgetView(entry: $0) }
            .configurationDisplayName("Günlük adım")
            .description("Çalışma serini ve bugünkü ders hedefini takip et.")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

#if DEBUG
struct StreakWidgetPreviews: PreviewProvider {
    static var previews: some View {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            ForEach([WidgetFamily.systemSmall, .systemMedium], id: \.self) { family in
                StreakWidgetView(entry: StreakEntry(date: Date(), snapshot: StreakSnapshot(days: [])))
                    .environment(\.colorScheme, scheme)
                    .previewContext(WidgetPreviewContext(family: family))
                    .previewDisplayName("\(scheme) · \(family)")
            }
        }
    }
}
#endif
