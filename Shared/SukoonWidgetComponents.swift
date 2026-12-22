import SwiftUI

// MARK: - Minimal Progress Ring
struct ProgressRingView: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.11), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1.0, max(0.0, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

// MARK: - Minimal Analog Clock Dial
struct MiniAnalogClockView: View {
    let date: Date
    let accent: Color
    var size: CGFloat = 78

    var body: some View {
        let cal = Calendar.current
        let hour = Double(cal.component(.hour, from: date) % 12)
        let minute = Double(cal.component(.minute, from: date))
        let second = Double(cal.component(.second, from: date))

        let hourAngle = (hour + minute / 60.0) * 30.0
        let minuteAngle = (minute + second / 60.0) * 6.0

        ZStack {
            Circle()
                .fill(Color.white.opacity(0.025))
                .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1.2))

            ForEach(0..<12, id: \.self) { i in
                let isMajor = i % 3 == 0
                Capsule()
                    .fill(isMajor ? accent : Color.white.opacity(0.32))
                    .frame(width: isMajor ? 2 : 1, height: isMajor ? 7 : 4)
                    .offset(y: -(size / 2) + 8)
                    .rotationEffect(.degrees(Double(i) * 30))
            }

            // Hour hand
            Capsule()
                .fill(Color.sukoonTextPrimary)
                .frame(width: 2.6, height: size * 0.25)
                .offset(y: -size * 0.125)
                .rotationEffect(.degrees(hourAngle))

            // Minute hand
            Capsule()
                .fill(Color.sukoonTextPrimary.opacity(0.85))
                .frame(width: 1.8, height: size * 0.34)
                .offset(y: -size * 0.17)
                .rotationEffect(.degrees(minuteAngle))

            Circle()
                .fill(accent)
                .frame(width: 5, height: 5)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Flip Clock Digits Pair
struct FlipDigitsView: View {
    let hour: String
    let minute: String
    var fontSize: CGFloat = 30

    var body: some View {
        HStack(spacing: 6) {
            tile(hour)
            Text(":")
                .font(.system(size: fontSize * 0.72, weight: .light, design: .rounded))
                .foregroundStyle(Color.sukoonTextMuted)
            tile(minute)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func tile(_ value: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x202024), Color(hex: 0x131316)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
            Rectangle()
                .fill(Color.black.opacity(0.65))
                .frame(height: 1)
            Text(value)
                .font(.system(size: fontSize, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color.sukoonTextPrimary)
        }
        .frame(minWidth: fontSize * 1.75, minHeight: fontSize * 1.45)
    }
}

// MARK: - Minimal Week Strip
struct WeekCalendarStripView: View {
    let date: Date
    let isArabic: Bool
    let accent: Color

    var body: some View {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: date) - 1 // 0 = Sun
        let start = cal.date(byAdding: .day, value: -weekday, to: cal.startOfDay(for: date)) ?? date
        let labels = isArabic ? ["ح", "ن", "ث", "ر", "خ", "ج", "س"] : ["S", "M", "T", "W", "T", "F", "S"]

        HStack(spacing: 4) {
            ForEach(0..<7, id: \.self) { idx in
                let d = cal.date(byAdding: .day, value: idx, to: start) ?? date
                let isToday = idx == weekday
                VStack(spacing: 2) {
                    Text(labels[idx])
                        .font(.system(size: 10, weight: isToday ? .semibold : .regular))
                        .foregroundStyle(isToday ? Color.sukoonTextPrimary : Color.sukoonTextMuted)
                    Text("\(cal.component(.day, from: d))")
                        .font(.system(size: 11, weight: isToday ? .semibold : .regular, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(isToday ? accent : Color.sukoonTextSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isToday ? Color.white.opacity(0.10) : Color.clear)
                )
            }
        }
    }
}
