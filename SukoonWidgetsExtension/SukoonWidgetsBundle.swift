import WidgetKit
import SwiftUI

@main
struct SukoonWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ClockDateWidget()
        PrayerAzkarWidget()
        PhotoQuoteWidget()
        DashboardWidget()
        CountdownWidget()
    }
}
