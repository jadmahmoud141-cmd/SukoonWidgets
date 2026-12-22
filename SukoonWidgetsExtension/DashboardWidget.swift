import WidgetKit
import SwiftUI
import AppIntents

struct DashboardWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SukoonTimelineEntry

    private var state: SukoonState { entry.state }
    private var isAr: Bool { state.language.isArabic }
    private var accent: Color { state.accent.color }

    var body: some View {
        let doneCount = state.tasks.filter(\.isDone).count
        let visibleTasks = Array(state.tasks.prefix(family == .systemLarge ? 6 : 3))

        VStack(alignment: .leading, spacing: 10) {
            // Top bar: Weather + Battery
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "cloud.moon.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(accent)
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 5) {
                            Text("\(state.temperatureC)°")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(Color.sukoonTextPrimary)
                            Text(state.weatherConditionText)
                                .font(.system(size: 11))
                                .foregroundStyle(Color.sukoonTextSecondary)
                                .lineLimit(1)
                        }
                        Text(state.city.displayName(isArabic: isAr))
                            .font(.system(size: 10))
                            .foregroundStyle(Color.sukoonTextMuted)
                    }
                }

                Spacer(minLength: 4)

                // Battery pill
                HStack(spacing: 6) {
                    ProgressRingView(progress: Double(entry.batteryPercent) / 100.0, lineWidth: 2.4, color: accent)
                        .frame(width: 18, height: 18)
                    Text("\(entry.batteryPercent)%")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Color.sukoonTextPrimary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.05), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 0.7))
            }

            Divider().overlay(Color.white.opacity(0.08))

            // Week Calendar Strip (Large & Medium)
            if family == .systemLarge {
                WeekCalendarStripView(date: entry.date, isArabic: isAr, accent: accent)
                Divider().overlay(Color.white.opacity(0.08))
            }

            // Interactive To-Do List
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(isAr ? "مهام اليوم" : "Today's Tasks")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.sukoonTextSecondary)
                    Spacer()
                    Text("\(doneCount)/\(state.tasks.count)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(accent)
                }

                ForEach(visibleTasks) { task in
                    Button(intent: ToggleTaskIntent(taskID: task.id)) {
                        HStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .stroke(task.isDone ? accent : Color.white.opacity(0.28), lineWidth: 1.3)
                                    .frame(width: 16, height: 16)
                                if task.isDone {
                                    Circle().fill(accent).frame(width: 16, height: 16)
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(Color.black)
                                }
                            }
                            Text(task.title)
                                .font(.system(size: 12))
                                .foregroundStyle(task.isDone ? Color.sukoonTextMuted : Color.sukoonTextPrimary)
                                .strikethrough(task.isDone)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            if family == .systemLarge {
                Spacer(minLength: 0)
            }
        }
        .padding(14)
        .environment(\.layoutDirection, state.language.layoutDirection)
        .sukoonWidgetBackground(state)
    }
}

struct DashboardWidget: Widget {
    let kind: String = "SukoonDashboardWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SukoonTimelineProvider(refreshMinutes: 15)) { entry in
            DashboardWidgetView(entry: entry)
        }
        .configurationDisplayName("سُكون — الطقس والبطارية والمهام")
        .description("لوحة يومية فيها الطقس، نسبة البطارية، تقويم الأسبوع، ومهام تفاعلية.")
        .supportedFamilies([.systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
