import WidgetKit
import SwiftUI

struct ClockDateWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SukoonTimelineEntry

    private var state: SukoonState { entry.state }
    private var isAr: Bool { state.language.isArabic }
    private var accent: Color { state.accent.color }

    var body: some View {
        Group {
            switch family {
            case .accessoryInline:
                inlineLockView
            case .accessoryCircular:
                circularLockView
            case .accessoryRectangular:
                rectangularLockView
            case .systemSmall:
                smallHomeView
            default:
                mediumHomeView
            }
        }
        .environment(\.layoutDirection, state.language.layoutDirection)
        .environment(\.locale, state.language.locale)
        .sukoonWidgetBackground(state)
    }

    private var smallHomeView: some View {
        let parts = SukoonDateFormatter.timeParts(date: entry.date, use24Hour: state.use24Hour, isArabic: isAr)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle().fill(accent).frame(width: 6, height: 6)
                Text(state.city.displayName(isArabic: isAr))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.sukoonTextSecondary)
                Spacer()
            }

            Spacer(minLength: 0)

            if state.clockStyle == .analog {
                MiniAnalogClockView(date: entry.date, accent: accent, size: 70)
                    .frame(maxWidth: .infinity)
            } else if state.clockStyle == .flip {
                FlipDigitsView(hour: parts.hour, minute: parts.minute, fontSize: 21)
                    .frame(maxWidth: .infinity)
            } else {
                Text("\(parts.hour):\(parts.minute)")
                    .font(.system(size: 38, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color.sukoonTextPrimary)
                    .environment(\.layoutDirection, .leftToRight)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: 2) {
                Text(SukoonDateFormatter.gregorian(date: entry.date, isArabic: isAr))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.sukoonTextPrimary)
                    .lineLimit(1)
                if state.showSecondsAndHijri {
                    Text(SukoonDateFormatter.hijri(date: entry.date, isArabic: isAr))
                        .font(.system(size: 10))
                        .foregroundStyle(Color.sukoonTextMuted)
                        .lineLimit(1)
                }
            }
        }
        .padding(14)
    }

    private var mediumHomeView: some View {
        let parts = SukoonDateFormatter.timeParts(date: entry.date, use24Hour: state.use24Hour, isArabic: isAr)
        return HStack(spacing: 14) {
            if state.clockStyle == .analog {
                MiniAnalogClockView(date: entry.date, accent: accent, size: 92)
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(state.city.displayName(isArabic: isAr)) · \(parts.hour):\(parts.minute)\(state.use24Hour ? "" : " \(parts.ampm)")")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(accent)
                    Text(SukoonDateFormatter.gregorian(date: entry.date, isArabic: isAr))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.sukoonTextPrimary)
                    if state.showSecondsAndHijri {
                        Text(SukoonDateFormatter.hijri(date: entry.date, isArabic: isAr))
                            .font(.system(size: 12))
                            .foregroundStyle(Color.sukoonTextSecondary)
                    }
                }
                Spacer(minLength: 0)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    if state.clockStyle == .flip {
                        FlipDigitsView(hour: parts.hour, minute: parts.minute, fontSize: 32)
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(parts.hour):\(parts.minute)")
                                .font(.system(size: 50, weight: .ultraLight, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(Color.sukoonTextPrimary)
                            if !state.use24Hour {
                                Text(parts.ampm)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(accent)
                            }
                        }
                        .environment(\.layoutDirection, .leftToRight)
                    }

                    Text(SukoonDateFormatter.gregorian(date: entry.date, isArabic: isAr))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.sukoonTextPrimary)

                    if state.showSecondsAndHijri {
                        Text(SukoonDateFormatter.hijri(date: entry.date, isArabic: isAr))
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sukoonTextMuted)
                    }
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 6) {
                    Circle().fill(accent).frame(width: 8, height: 8)
                    Text(state.city.displayName(isArabic: isAr))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.sukoonTextSecondary)
                    Text(isAr ? "سُكون" : "Sukoon")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.sukoonTextMuted)
                }
            }
        }
        .padding(16)
    }

    private var inlineLockView: some View {
        Text("\(SukoonDateFormatter.hijri(date: entry.date, isArabic: isAr)) · \(state.temperatureC)°")
    }

    private var circularLockView: some View {
        let parts = SukoonDateFormatter.timeParts(date: entry.date, use24Hour: state.use24Hour, isArabic: isAr)
        return ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Text(parts.hour).font(.system(size: 16, weight: .semibold, design: .rounded)).monospacedDigit()
                Text(parts.minute).font(.system(size: 14, weight: .light, design: .rounded)).monospacedDigit()
            }
        }
    }

    private var rectangularLockView: some View {
        let parts = SukoonDateFormatter.timeParts(date: entry.date, use24Hour: state.use24Hour, isArabic: isAr)
        return VStack(alignment: .leading, spacing: 2) {
            Text("\(parts.hour):\(parts.minute) \(state.use24Hour ? "" : parts.ampm)")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Text(SukoonDateFormatter.gregorian(date: entry.date, isArabic: isAr))
                .font(.system(size: 12))
                .lineLimit(1)
            Text(SukoonDateFormatter.hijri(date: entry.date, isArabic: isAr))
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

struct ClockDateWidget: Widget {
    let kind: String = "SukoonClockDateWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SukoonTimelineProvider(refreshMinutes: 1)) { entry in
            ClockDateWidgetView(entry: entry)
        }
        .configurationDisplayName("سُكون — الساعة والتاريخ")
        .description("ساعة عصرية رقمية أو فليب أو عقارب مع التاريخ الميلادي والهجري.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}
