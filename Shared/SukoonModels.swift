import Foundation

// MARK: - To-Do Task
struct SukoonTask: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isDone: Bool = false
}

// MARK: - Prayer City
struct SukoonCity: Identifiable, Codable, Hashable {
    let id: String
    let nameAr: String
    let nameEn: String
    let latitude: Double
    let longitude: Double
    let timeZoneIdentifier: String
    let defaultTempC: Int
    let conditionAr: String
    let conditionEn: String

    func displayName(isArabic: Bool) -> String {
        isArabic ? nameAr : nameEn
    }

    func condition(isArabic: Bool) -> String {
        isArabic ? conditionAr : conditionEn
    }

    static let egyptCities: [SukoonCity] = [
        SukoonCity(id: "sohag", nameAr: "سوهاج", nameEn: "Sohag",
                   latitude: 26.5569, longitude: 31.6948, timeZoneIdentifier: "Africa/Cairo",
                   defaultTempC: 21, conditionAr: "سماء صافية", conditionEn: "Clear Sky"),
        SukoonCity(id: "cairo", nameAr: "القاهرة", nameEn: "Cairo",
                   latitude: 30.0444, longitude: 31.2357, timeZoneIdentifier: "Africa/Cairo",
                   defaultTempC: 19, conditionAr: "غائم جزئياً", conditionEn: "Partly Cloudy"),
        SukoonCity(id: "alex", nameAr: "الإسكندرية", nameEn: "Alexandria",
                   latitude: 31.2001, longitude: 29.9187, timeZoneIdentifier: "Africa/Cairo",
                   defaultTempC: 18, conditionAr: "نسيم بارد", conditionEn: "Cool Breeze"),
        SukoonCity(id: "giza", nameAr: "الجيزة", nameEn: "Giza",
                   latitude: 30.0131, longitude: 31.2089, timeZoneIdentifier: "Africa/Cairo",
                   defaultTempC: 19, conditionAr: "سماء صافية", conditionEn: "Clear Sky"),
        SukoonCity(id: "mansoura", nameAr: "المنصورة", nameEn: "Mansoura",
                   latitude: 31.0409, longitude: 31.3785, timeZoneIdentifier: "Africa/Cairo",
                   defaultTempC: 17, conditionAr: "لطيف", conditionEn: "Mild"),
        SukoonCity(id: "aswan", nameAr: "أسوان", nameEn: "Aswan",
                   latitude: 24.0889, longitude: 32.8998, timeZoneIdentifier: "Africa/Cairo",
                   defaultTempC: 24, conditionAr: "مشمس ودافئ", conditionEn: "Sunny & Warm")
    ]

    static func byID(_ id: String) -> SukoonCity {
        egyptCities.first(where: { $0.id == id }) ?? egyptCities[0]
    }
}

// MARK: - Curated Azkar & Quotes
struct LocalizedPhrase: Hashable {
    let ar: String
    let en: String

    func text(isArabic: Bool) -> String {
        isArabic ? ar : en
    }
}

enum SukoonContent {
    static let azkar: [LocalizedPhrase] = [
        LocalizedPhrase(ar: "سبحان الله وبحمده", en: "SubhanAllah wa bihamdihi"),
        LocalizedPhrase(ar: "الحمد لله حمداً كثيراً", en: "Alhamdulillah"),
        LocalizedPhrase(ar: "الله أكبر", en: "Allahu Akbar"),
        LocalizedPhrase(ar: "أستغفر الله العظيم", en: "Astaghfirullah al-Azim"),
        LocalizedPhrase(ar: "لا حول ولا قوة إلا بالله", en: "La hawla wa la quwwata illa billah")
    ]

    static let quotes: [LocalizedPhrase] = [
        LocalizedPhrase(ar: "الهدوء ليس فراغاً.. الهدوء مساحة للتركيز.", en: "Calm is not emptiness; it is room to focus."),
        LocalizedPhrase(ar: "خطوة صغيرة كل يوم تصنع فرقاً كبيراً.", en: "Small daily steps quietly build great things."),
        LocalizedPhrase(ar: "دع البساطة تحكم تفاصيل يومك.", en: "Let simplicity shape the rhythm of your day."),
        LocalizedPhrase(ar: "ابدأ يومك بنية طيبة وقلبٍ مطمئن.", en: "Begin with gentle intent and a steady heart.")
    ]
}

// MARK: - Shared App & Widget State
struct SukoonState: Codable, Equatable {
    var language: SukoonLanguage = .ar
    var accent: SukoonAccent = .champagne
    var surface: SukoonSurface = .matte
    var cornerRadius: Double = 22

    // Clock
    var clockStyle: SukoonClockStyle = .digital
    var use24Hour: Bool = false
    var showSecondsAndHijri: Bool = true

    // Prayer & Azkar
    var cityID: String = "sohag"
    var zekrIndex: Int = 0
    var zekrCount: Int = 0

    // Photo & Quote
    var artTheme: SukoonArtTheme = .dune
    var quoteIndex: Int = 0
    var customQuote: String = ""
    var hasCustomPhoto: Bool = false

    // Weather / Tasks / Dashboard
    var customTempC: Int? = nil
    var customWeatherNote: String? = nil
    var tasks: [SukoonTask] = [
        SukoonTask(title: "مراجعة الخطة الأسبوعية", isDone: true),
        SukoonTask(title: "مكالمة سريعة مع الفريق", isDone: false),
        SukoonTask(title: "مشي ٣٠ دقيقة مساءً", isDone: false),
        SukoonTask(title: "قراءة ١٥ صفحة قبل النوم", isDone: true)
    ]

    // Countdown
    var eventTitle: String = "بداية السنة الجديدة"
    var eventDate: Date = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1)) ?? Date().addingTimeInterval(86400 * 10)
    var eventCreatedAt: Date = Date().addingTimeInterval(-86400 * 20)

    var city: SukoonCity {
        SukoonCity.byID(cityID)
    }

    var activeQuoteText: String {
        let trimmed = customQuote.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        let safeIndex = abs(quoteIndex) % SukoonContent.quotes.count
        return SukoonContent.quotes[safeIndex].text(isArabic: language.isArabic)
    }

    var activeZekrText: String {
        let safeIndex = abs(zekrIndex) % SukoonContent.azkar.count
        return SukoonContent.azkar[safeIndex].text(isArabic: language.isArabic)
    }

    var temperatureC: Int {
        customTempC ?? city.defaultTempC
    }

    var weatherConditionText: String {
        if let note = customWeatherNote?.trimmingCharacters(in: .whitespacesAndNewlines), !note.isEmpty {
            return note
        }
        return city.condition(isArabic: language.isArabic)
    }
}
