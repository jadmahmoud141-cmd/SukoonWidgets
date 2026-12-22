import WidgetKit
import SwiftUI

struct CountdownWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SukoonTimelineEntry

    private var state: SukoonState { entry.state }
    private var isAr: Bool { state.language.isArabic }
    private var accent: Color { state.accent.color }

    var body: some View {
        let daysLeft = SukoonDateFormatter.daysRemaining(to: state.eventDate, from: entry.date)
        let totalSpan = max(1, state.eventDate.timeIntervalSince(state.eventCreatedAt))
        let elapsed = max(0, entry.date.timeIntervalSince(state.eventCreatedAt))
        let progress = min(1.0, max(0.08, elapsed / totalSpan))

        Group {
            switch family {
            case .accessoryCircular:
                ZStack {
                    ProgressRingView(progress: progress, lineWidth: 3.5, color: .white)
                    VStack(spacing: -2) {
                        Text("\(daysLeft)")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                        Text(isAr ? "يوم" : "d")
                            .font(.system(size: 9))
                    }
                }
            default:
                VStack(spacing: 8) {
                    HStack {
                        Text(isAr ? "عدّ تنازلي" : "Countdown")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sukoonTextSecondary)
                        Spacer()
                        Text("\(Int((progress * 100).rounded()))%")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(accent)
                    }

                    Spacer(minLength: 0)

                    ZStack {
                        ProgressRingView(progress: progress, lineWidth: 5, color: accent)
                            .frame(width: 74, height: 74)
                        VStack(spacing: 0) {
                            Text("\(daysLeft)")
                                .font(.system(size: 24, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(Color.sukoonTextPrimary)
                            Text(isAr ? "يوم" : "days")
                                .font(.system(size: 10))
                                .foregroundStyle(Color.sukoonTextSecondary)
                        }
                    }

                    Spacer(minLength: 0)

                    VStack(spacing: 2) {
                        Text(state.eventTitle)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.sukoonTextPrimary)
                            .lineLimit(1)
                        Text(SukoonDateFormatter.gregorian(date: state.eventDate, isArabic: isAr))
                            .font(.system(size: 10))
                            .foregroundStyle(Color.sukoonTextMuted)
                            .lineLimit(1)
                    }
                }
                .padding(14)
            }
        }
        .environment(\.layoutDirection, state.language.layoutDirection)
        .sukoonWidgetBackground(state)
    }
}

struct CountdownWidget: Widget {
    let kind: String = "SukoonCountdownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SukoonTimelineProvider(refreshMinutes: 60)) { entry in
            CountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("سُكون — العدّ التنازلي")
        .description("تابع الأيام المتبقية لمناسباتك المهمة بحلقة تقدّم بسيطة وأنيقة.")
        .supportedFamilies([.systemSmall, .accessoryCircular])
        .contentMarginsDisabled()
    }
}
