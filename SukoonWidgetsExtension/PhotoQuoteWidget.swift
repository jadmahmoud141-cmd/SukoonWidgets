import WidgetKit
import SwiftUI
import AppIntents

struct PhotoQuoteWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SukoonTimelineEntry

    private var state: SukoonState { entry.state }
    private var isAr: Bool { state.language.isArabic }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backgroundLayer

            LinearGradient(
                colors: [Color.black.opacity(0.18), Color.black.opacity(0.45), Color.black.opacity(0.84)],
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
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.7))

                    Spacer()

                    Button(intent: CycleQuoteIntent()) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.85))
                            .padding(6)
                            .background(Color.black.opacity(0.32), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 0)

                Text("“\(state.activeQuoteText)”")
                    .font(.system(size: family == .systemSmall ? 13 : 15, weight: .medium))
                    .foregroundStyle(Color.white)
                    .lineSpacing(3)
                    .lineLimit(family == .systemSmall ? 4 : 3)
            }
            .padding(14)
        }
        .environment(\.layoutDirection, state.language.layoutDirection)
        .containerBackground(for: .widget) { Color.black }
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        if state.hasCustomPhoto, let img = SukoonStore.shared.loadCustomPhoto() {
            Image(uiImage: img)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                state.artTheme.gradient
                Circle()
                    .fill(state.accent.color.opacity(0.14))
                    .frame(width: 140, height: 140)
                    .blur(radius: 26)
                    .offset(x: 60, y: -35)
            }
        }
    }
}

struct PhotoQuoteWidget: Widget {
    let kind: String = "SukoonPhotoQuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SukoonTimelineProvider(refreshMinutes: 60)) { entry in
            PhotoQuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("سُكون — صور واقتباسات")
        .description("اعرض صورتك المفضلة أو خلفية فنية داكنة مع عبارة يومية متجددة.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
