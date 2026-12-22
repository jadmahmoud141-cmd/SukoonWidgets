import WidgetKit
import SwiftUI

struct SukoonTimelineEntry: TimelineEntry {
    let date: Date
    let state: SukoonState
    let batteryPercent: Int
}

struct SukoonTimelineProvider: TimelineProvider {
    let refreshMinutes: Int

    init(refreshMinutes: Int = 15) {
        self.refreshMinutes = refreshMinutes
    }

    func placeholder(in context: Context) -> SukoonTimelineEntry {
        SukoonTimelineEntry(date: Date(), state: SukoonState(), batteryPercent: 82)
    }

    func getSnapshot(in context: Context, completion: @escaping (SukoonTimelineEntry) -> Void) {
        completion(currentEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SukoonTimelineEntry>) -> Void) {
        let now = Date()
        var entries: [SukoonTimelineEntry] = []
        let calendar = Calendar.current

        if refreshMinutes <= 1 {
            // Generate minute-by-minute timeline entries for the next 60 minutes (ideal for Clock)
            let start = calendar.date(bySetting: .second, value: 0, of: now) ?? now
            for offset in 0..<60 {
                let d = calendar.date(byAdding: .minute, value: offset, to: start) ?? now
                entries.append(currentEntry(at: d))
            }
            let nextReload = calendar.date(byAdding: .minute, value: 60, to: start) ?? now.addingTimeInterval(3600)
            completion(Timeline(entries: entries, policy: .after(nextReload)))
        } else {
            entries.append(currentEntry(at: now))
            let nextReload = calendar.date(byAdding: .minute, value: refreshMinutes, to: now) ?? now.addingTimeInterval(Double(refreshMinutes * 60))
            completion(Timeline(entries: entries, policy: .after(nextReload)))
        }
    }

    private func currentEntry(at date: Date) -> SukoonTimelineEntry {
        let state = SukoonStore.shared.load()
        return SukoonTimelineEntry(date: date, state: state, batteryPercent: SukoonDeviceInfo.batteryPercent())
    }
}

// MARK: - Container Surface Helper
extension View {
    func sukoonWidgetBackground(_ state: SukoonState) -> some View {
        containerBackground(for: .widget) {
            state.surface.cardFill
        }
    }
}
