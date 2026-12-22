import SwiftUI

struct HomePreviewView: View {
    @EnvironmentObject private var vm: SukoonViewModel

    private var state: SukoonState { vm.state }
    private var isAr: Bool { state.language.isArabic }
    private var accent: Color { state.accent.color }

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let now = timeline.date
                ScrollView {
                    VStack(spacing: 14) {
                        // Header subtitle
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(isAr ? "معاينة حية للويدجيتس" : "Live Widget Preview")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.sukoonTextSecondary)
                                Text(isAr ? "اضغط على الساعة أو الذكر أو المهام للتجربة" : "Tap clock, azkar, or tasks to interact")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Color.sukoonTextMuted)
                            }
                            Spacer()
                            Button {
                                vm.state.language = isAr ? .en : .ar
                            } label: {
                                Text(isAr ? "EN" : "AR")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(accent)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(accent.opacity(0.14), in: Capsule())
                            }
                        }

                        // 1. Clock & Date Card
                        Button {
                            vm.cycleClockStyle()
                        } label: {
                            clockPreviewCard(now: now)
                        }
                        .buttonStyle(.plain)

                        // 2. Prayer + Countdown Row
                        HStack(spacing: 12) {
                            prayerPreviewCard(now: now)
                            countdownPreviewCard(now: now)
                        }

                        // 3. Weather + Battery + Week + To-Do
                        dashboardPreviewCard(now: now)

                        // 4. Photo & Quote
                        photoQuotePreviewCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .background(Color.sukoonBg.ignoresSafeArea())
            .navigationTitle(isAr ? "سُكون" : "Sukoon")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func previewCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(state.surface.cardFill, in: RoundedRectangle(cornerRadius: state.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: state.cornerRadius, style: .continuous)
                    .stroke(state.surface.borderColor, lineWidth: 1)
            )
    }

    private func clockPreviewCard(now: Date) -> some View {
        let parts = SukoonDateFormatter.timeParts(date: now, use24Hour: state.use24Hour, isArabic: isAr)
        return previewCard {
            HStack(spacing: 16) {
                if state.clockStyle == .analog {
                    MiniAnalogClockView(date: now, accent: accent, size: 84)
                }
                VStack(alignment: .leading, spacing: 5) {
                    if state.clockStyle == .flip {
                        FlipDigitsView(hour: parts.hour, minute: parts.minute, fontSize: 30)
                    } else if state.clockStyle == .digital {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(parts.hour):\(parts.minute)")
                                .font(.system(size: 46, weight: .ultraLight, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(Color.sukoonTextPrimary)
                            if state.showSecondsAndHijri {
                                Text(parts.second)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(accent)
                            }
                            if !state.use24Hour {
                                Text(parts.ampm)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Color.sukoonTextSecondary)
                            }
                        }
                        .environment(\.layoutDirection, .leftToRight)
                    } else {
                        Text("\(parts.hour):\(parts.minute)\(state.use24Hour ? "" : " \(parts.ampm)")")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(accent)
                    }

                    Text(SukoonDateFormatter.gregorian(date: now, isArabic: isAr))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.sukoonTextPrimary)
                    if state.showSecondsAndHijri {
                        Text(SukoonDateFormatter.hijri(date: now, isArabic: isAr))
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sukoonTextMuted)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(16)
        }
    }

    private func prayerPreviewCard(now: Date) -> some View {
        let info = PrayerTimeCalculator.nextPrayer(for: state.city, now: now)
        return previewCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(isAr ? "الصلاة القادمة" : "Next Prayer")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sukoonTextSecondary)
                    Spacer()
                    Image(systemName: "moon.stars")
                        .font(.system(size: 12))
                        .foregroundStyle(accent)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(info.next.displayName(isArabic: isAr))
                        .font(.system(size: 19, weight: .semibold))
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
                    .padding(.top, 4)
                    Text(info.remainingText(isArabic: isAr))
                        .font(.system(size: 10))
                        .foregroundStyle(Color.sukoonTextMuted)
                }

                Divider().overlay(Color.white.opacity(0.08))

                Button { vm.incrementZekr() } label: {
                    HStack(spacing: 6) {
                        Text(state.activeZekrText)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sukoonTextPrimary)
                            .lineLimit(1)
                        Spacer(minLength: 2)
                        Text("\(state.zekrCount)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(accent.opacity(0.18), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .frame(minHeight: 168)
        }
    }

    private func countdownPreviewCard(now: Date) -> some View {
        let days = SukoonDateFormatter.daysRemaining(to: state.eventDate, from: now)
        let total = max(1, state.eventDate.timeIntervalSince(state.eventCreatedAt))
        let elapsed = max(0, now.timeIntervalSince(state.eventCreatedAt))
        let progress = min(1.0, max(0.08, elapsed / total))

        return previewCard {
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

                ZStack {
                    ProgressRingView(progress: progress, lineWidth: 5, color: accent)
                        .frame(width: 72, height: 72)
                    VStack(spacing: 0) {
                        Text("\(days)")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Color.sukoonTextPrimary)
                        Text(isAr ? "يوم" : "days")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.sukoonTextSecondary)
                    }
                }

                Text(state.eventTitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.sukoonTextPrimary)
                    .lineLimit(1)
            }
            .padding(14)
            .frame(minHeight: 168)
        }
    }

    private func dashboardPreviewCard(now: Date) -> some View {
        let done = state.tasks.filter(\.isDone).count
        let battery = SukoonDeviceInfo.batteryPercent()
        return previewCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "cloud.moon.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(accent)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(state.temperatureC)° · \(state.weatherConditionText)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color.sukoonTextPrimary)
                            Text(state.city.displayName(isArabic: isAr))
                                .font(.system(size: 11))
                                .foregroundStyle(Color.sukoonTextMuted)
                        }
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        ProgressRingView(progress: Double(battery) / 100.0, lineWidth: 2.4, color: accent)
                            .frame(width: 18, height: 18)
                        Text("\(battery)%")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Color.sukoonTextPrimary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.05), in: Capsule())
                }

                WeekCalendarStripView(date: now, isArabic: isAr, accent: accent)

                Divider().overlay(Color.white.opacity(0.08))

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(isAr ? "مهام اليوم" : "Today's Tasks")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.sukoonTextSecondary)
                        Spacer()
                        Text("\(done)/\(state.tasks.count)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(accent)
                    }

                    ForEach(state.tasks.prefix(4)) { task in
                        Button { vm.toggleTask(task.id) } label: {
                            HStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .stroke(task.isDone ? accent : Color.white.opacity(0.28), lineWidth: 1.3)
                                        .frame(width: 18, height: 18)
                                    if task.isDone {
                                        Circle().fill(accent).frame(width: 18, height: 18)
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(Color.black)
                                    }
                                }
                                Text(task.title)
                                    .font(.system(size: 13))
                                    .foregroundStyle(task.isDone ? Color.sukoonTextMuted : Color.sukoonTextPrimary)
                                    .strikethrough(task.isDone)
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(14)
        }
    }

    private var photoQuotePreviewCard: some View {
        Button { vm.cycleQuote() } label: {
            ZStack(alignment: .bottomLeading) {
                if let img = vm.customPhoto {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 132)
                        .clipped()
                } else {
                    state.artTheme.gradient
                        .frame(height: 132)
                }

                LinearGradient(
                    colors: [Color.black.opacity(0.16), Color.black.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(isAr ? "عبارة اليوم" : "Daily Quote")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.9))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.black.opacity(0.35), in: Capsule())
                        Spacer()
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.white.opacity(0.8))
                    }
                    Spacer()
                    Text("“\(state.activeQuoteText)”")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.white)
                        .lineSpacing(3)
                }
                .padding(14)
            }
            .frame(height: 132)
            .clipShape(RoundedRectangle(cornerRadius: state.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: state.cornerRadius, style: .continuous)
                    .stroke(state.surface.borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
