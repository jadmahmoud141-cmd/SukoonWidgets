import Foundation

// MARK: - Prayer Entry
struct PrayerEntry: Identifiable, Hashable {
    let id: String
    let nameAr: String
    let nameEn: String
    let date: Date

    func displayName(isArabic: Bool) -> String {
        isArabic ? nameAr : nameEn
    }
}

struct NextPrayerInfo {
    let current: PrayerEntry?
    let next: PrayerEntry
    let progress: Double
    let remainingMinutes: Int

    func remainingText(isArabic: Bool) -> String {
        let hours = remainingMinutes / 60
        let mins = remainingMinutes % 60
        if isArabic {
            if hours > 0 { return "بعد \(hours) س \(mins) د" }
            return "بعد \(mins) د"
        } else {
            if hours > 0 { return "in \(hours)h \(mins)m" }
            return "in \(mins)m"
        }
    }
}

// MARK: - Offline Astronomical Prayer Time Calculator (Egyptian General Authority of Survey)
enum PrayerTimeCalculator {
    private static let fajrAngle = 19.5
    private static let ishaAngle = 17.5

    static func schedule(for city: SukoonCity, on date: Date) -> [PrayerEntry] {
        let tz = TimeZone(identifier: city.timeZoneIdentifier) ?? .current
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz

        let comps = cal.dateComponents([.year, .month, .day], from: date)
        guard let y = comps.year, let m = comps.month, let d = comps.day else { return [] }

        let jd = julianDate(year: y, month: m, day: d)
        let decl = sunDeclination(jd: jd)
        let eqTime = equationOfTime(jd: jd)
        let tzHours = Double(tz.secondsFromGMT(for: date)) / 3600.0
        let noon = 12.0 + tzHours - (city.longitude / 15.0) - (eqTime / 60.0)

        let lat = city.latitude
        let fajrH = noon - hourAngle(lat: lat, decl: decl, angle: fajrAngle) / 15.0
        let dhuhrH = noon
        let asrH = noon + asrHourAngle(lat: lat, decl: decl) / 15.0
        let maghribH = noon + hourAngle(lat: lat, decl: decl, angle: 0.833) / 15.0
        let ishaH = noon + hourAngle(lat: lat, decl: decl, angle: ishaAngle) / 15.0

        func dateAt(hours: Double) -> Date {
            let clamped = (hours.truncatingRemainder(dividingBy: 24) + 24).truncatingRemainder(dividingBy: 24)
            let hh = Int(clamped)
            let mm = Int(((clamped - Double(hh)) * 60.0).rounded())
            var c = DateComponents()
            c.year = y; c.month = m; c.day = d
            c.hour = hh + (mm / 60)
            c.minute = mm % 60
            return cal.date(from: c) ?? date
        }

        return [
            PrayerEntry(id: "fajr", nameAr: "الفجر", nameEn: "Fajr", date: dateAt(hours: fajrH)),
            PrayerEntry(id: "dhuhr", nameAr: "الظهر", nameEn: "Dhuhr", date: dateAt(hours: dhuhrH)),
            PrayerEntry(id: "asr", nameAr: "العصر", nameEn: "Asr", date: dateAt(hours: asrH)),
            PrayerEntry(id: "maghrib", nameAr: "المغرب", nameEn: "Maghrib", date: dateAt(hours: maghribH)),
            PrayerEntry(id: "isha", nameAr: "العشاء", nameEn: "Isha", date: dateAt(hours: ishaH))
        ]
    }

    static func nextPrayer(for city: SukoonCity, now: Date) -> NextPrayerInfo {
        let todayList = schedule(for: city, on: now)
        if let idx = todayList.firstIndex(where: { $0.date > now }) {
            let next = todayList[idx]
            let prev = idx > 0 ? todayList[idx - 1] : schedule(for: city, on: now.addingTimeInterval(-86400)).last
            let total = max(1, next.date.timeIntervalSince(prev?.date ?? now.addingTimeInterval(-14400)))
            let elapsed = max(0, now.timeIntervalSince(prev?.date ?? now.addingTimeInterval(-14400)))
            let remainingMins = max(1, Int(ceil(next.date.timeIntervalSince(now) / 60.0)))
            return NextPrayerInfo(current: prev, next: next, progress: min(1, max(0.06, elapsed / total)), remainingMinutes: remainingMins)
        }

        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(86400)
        let nextFajr = schedule(for: city, on: tomorrow)[0]
        let lastIsha = todayList.last
        let total = max(1, nextFajr.date.timeIntervalSince(lastIsha?.date ?? now.addingTimeInterval(-14400)))
        let elapsed = max(0, now.timeIntervalSince(lastIsha?.date ?? now.addingTimeInterval(-14400)))
        let remainingMins = max(1, Int(ceil(nextFajr.date.timeIntervalSince(now) / 60.0)))
        return NextPrayerInfo(current: lastIsha, next: nextFajr, progress: min(1, max(0.06, elapsed / total)), remainingMinutes: remainingMins)
    }

    // MARK: - Math Helpers
    private static func deg2rad(_ d: Double) -> Double { d * .pi / 180.0 }
    private static func rad2deg(_ r: Double) -> Double { r * 180.0 / .pi }

    private static func julianDate(year: Int, month: Int, day: Int) -> Double {
        var y = Double(year)
        var m = Double(month)
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(y / 100.0)
        let b = 2.0 - a + floor(a / 4.0)
        return floor(365.25 * (y + 4716.0)) + floor(30.6001 * (m + 1.0)) + Double(day) + b - 1524.5
    }

    private static func sunDeclination(jd: Double) -> Double {
        let d = jd - 2451545.0
        let g = deg2rad((357.529 + 0.98560028 * d).truncatingRemainder(dividingBy: 360.0))
        let q = (280.459 + 0.98564736 * d).truncatingRemainder(dividingBy: 360.0)
        let l = deg2rad((q + 1.915 * sin(g) + 0.020 * sin(2 * g)).truncatingRemainder(dividingBy: 360.0))
        let e = deg2rad(23.439 - 0.00000036 * d)
        return rad2deg(asin(sin(e) * sin(l)))
    }

    private static func equationOfTime(jd: Double) -> Double {
        let d = jd - 2451545.0
        let g = deg2rad((357.529 + 0.98560028 * d).truncatingRemainder(dividingBy: 360.0))
        let q = (280.459 + 0.98564736 * d).truncatingRemainder(dividingBy: 360.0)
        let l = deg2rad((q + 1.915 * sin(g) + 0.020 * sin(2 * g)).truncatingRemainder(dividingBy: 360.0))
        let e = deg2rad(23.439 - 0.00000036 * d)
        var ra = rad2deg(atan2(cos(e) * sin(l), cos(l))) / 15.0
        ra = (ra + 24.0).truncatingRemainder(dividingBy: 24.0)
        var diff = q / 15.0 - ra
        if diff > 12 { diff -= 24 }
        if diff < -12 { diff += 24 }
        return diff * 60.0
    }

    private static func hourAngle(lat: Double, decl: Double, angle: Double) -> Double {
        let cosH = (-sin(deg2rad(angle)) - sin(deg2rad(lat)) * sin(deg2rad(decl))) /
                   (cos(deg2rad(lat)) * cos(deg2rad(decl)))
        let clamped = min(1.0, max(-1.0, cosH))
        return rad2deg(acos(clamped))
    }

    private static func asrHourAngle(lat: Double, decl: Double) -> Double {
        // Shafi / Egyptian standard (shadow factor = 1)
        let angle = -rad2deg(atan(1.0 / (1.0 + tan(deg2rad(abs(lat - decl))))))
        return hourAngle(lat: lat, decl: decl, angle: angle)
    }
}

// MARK: - Date Formatting Helpers (Gregorian & Hijri)
enum SukoonDateFormatter {
    static func gregorian(date: Date, isArabic: Bool) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: isArabic ? "ar_EG" : "en_US")
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = isArabic ? "EEEE d MMMM" : "EEEE, MMM d"
        return f.string(from: date)
    }

    static func hijri(date: Date, isArabic: Bool) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: isArabic ? "ar_EG" : "en_US")
        f.calendar = Calendar(identifier: .islamicUmmAlQura)
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: date)
    }

    static func time(date: Date, use24Hour: Bool, isArabic: Bool) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: isArabic ? "ar_EG" : "en_US")
        f.dateFormat = use24Hour ? "HH:mm" : "h:mm a"
        return f.string(from: date)
    }

    static func timeParts(date: Date, use24Hour: Bool, isArabic: Bool) -> (hour: String, minute: String, second: String, ampm: String) {
        let cal = Calendar.current
        let h24 = cal.component(.hour, from: date)
        let m = cal.component(.minute, from: date)
        let s = cal.component(.second, from: date)
        let hDisplay = use24Hour ? h24 : (h24 % 12 == 0 ? 12 : h24 % 12)
        let ampm = isArabic ? (h24 >= 12 ? "م" : "ص") : (h24 >= 12 ? "PM" : "AM")
        return (String(format: "%02d", hDisplay), String(format: "%02d", m), String(format: "%02d", s), ampm)
    }

    static func daysRemaining(to target: Date, from now: Date = Date()) -> Int {
        let cal = Calendar.current
        let start = cal.startOfDay(for: now)
        let end = cal.startOfDay(for: target)
        let diff = cal.dateComponents([.day], from: start, to: end).day ?? 0
        return max(0, diff)
    }
}
