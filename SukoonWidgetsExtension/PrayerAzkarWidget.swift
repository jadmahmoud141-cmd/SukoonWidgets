import WidgetKit
import SwiftUI
import AppIntents

struct PrayerAzkarWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SukoonTimelineEntry

    private var state: SukoonState { entry.state }
    private var isAr: Bool { state.language.isArabic }
    private var accent: Color { state.accent.color }

    var body: some View {
        let info = PrayerTimeCalculator.nextPrayer(for: state.city, now: entry.date)
        let schedule = PrayerTimeCalculator.schedule(for: state.city, on: entry.date)

        Group {
            switch family {
            case .accessoryCircular:
                VStack(spacing: 1) {
                    Image(systemName: "moon.stars")
                        .font(.system(size: 12))
                    Text(info.next.displayName(isArabic: isAr))
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "moon.stars")
                        Text(info.next.displayName(isArabic: isAr))
                            .fontWeight(.semibold)
                    }
                    .font(.system(size: 13))
                    Text("\(SukoonDateFormatter.time(date: info.next.date, use24Hour: state.use24Hour, isArabic: isAr)) · \(info.remainingText(isArabic: isAr))")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    Text(state.activeZekrText)
                        .font(.system(size: 10))
                        .lineLimit(1)
                }
            case .systemMedium:
                mediumView(info: info, schedule: schedule)
            default:
                smallView(info: info)
            }
        }
        .environment(\.layoutDirection, state.language.layoutDirection)
        .sukoonWidgetBackground(state)
    }

    private func smallView(info: NextPrayerInfo) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(isAr ? "الصلاة القادمة" : "Next Prayer")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.sukoonTextSecondary)
                Spacer()
                Image(systemName: "moon.stars")
                    .font(.system(size: 12))
                    .foregroundStyle(accent)
            }

            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: 3) {
                Text(info.next.displayName(isArabic: isAr))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.sukoonTextPrimary)
                Text(SukoonDateFormatter.time(date: info.next.date, use24Hour: state.use24Hour, isArabic: isAr))
                    .font(.system(size: 12, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color.sukoonTextSecondary)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.10))
                        Capsule().fill(accent).frame(width: geo.size.width * info.progress)
                    }
                }
                .frame(height: 4)
                .padding(.top, 2)

                Text(info.remainingText(isArabic: isAr))
                    .font(.system(size: 10))
                    .foregroundStyle(Color.sukoonTextMuted)
            }

            Spacer(minLength: 0)

            Divider().overlay(Color.white.opacity(0.08))

            Button(intent: IncrementZekrIntent()) {
                HStack(spacing: 6) {
                    Text(state.activeZekrText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.sukoonTextPrimary)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text("\(state.zekrCount)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accent.opacity(0.18), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
            .buttonStyle(.plain)
        }
        .padding(14)
    }

    private func mediumView(info: NextPrayerInfo, schedule: [PrayerEntry]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(state.city.displayName(isArabic: isAr)) · \(SukoonDateFormatter.hijri(date: entry.date, isArabic: isAr))")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sukoonTextMuted)
                    HStack(spacing: 8) {
                        Text(info.next.displayName(isArabic: isAr))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color.sukoonTextPrimary)
                        Text(info.remainingText(isArabic: isAr))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(accent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(accent.opacity(0.18), in: Capsule())
                    }
                }
                Spacer()
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(accent)
            }

            HStack(spacing: 6) {
                ForEach(schedule) { p in
                    let isNext = p.id == info.next.id
                    VStack(spacing: 3) {
                        Text(p.displayName(isArabic: isAr))
                            .font(.system(size: 10, weight: isNext ? .semibold : .regular))
                            .foregroundStyle(isNext ? accent : Color.sukoonTextSecondary)
                        Text(SukoonDateFormatter.time(date: p.date, use24Hour: true, isArabic: isAr))
                            .font(.system(size: 10, weight: isNext ? .semibold : .regular, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(isNext ? Color.sukoonTextPrimary : Color.sukoonTextMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isNext ? Color.white.opacity(0.10) : Color.white.opacity(0.03))
                    )
                }
            }

            HStack(spacing: 8) {
                Button(intent: IncrementZekrIntent()) {
                    HStack {
                        Text(state.activeZekrText)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.sukoonTextPrimary)
                            .lineLimit(1)
                        Spacer()
                        Text("\(state.zekrCount)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(accent)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Button(intent: NextZekrIntent()) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.sukoonTextSecondary)
                        .padding(7)
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
    }
}

struct PrayerAzkarWidget: Widget {
    let kind: String = "SukoonPrayerAzkarWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SukoonTimelineProvider(refreshMinutes: 5)) { entry in
            PrayerAzkarWidgetView(entry: entry)
        }
        .configurationDisplayName("سُكون — الصلاة والأذكار")
        .description("مواقيت الصلاة بتوقيت مدينتك، التاريخ الهجري، وعدّاد أذكار تفاعلي.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}
