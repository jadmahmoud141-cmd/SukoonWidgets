import AppIntents
import WidgetKit

// MARK: - Increment Zekr Counter from Widget
struct IncrementZekrIntent: AppIntent {
    static var title: LocalizedStringResource = "زيادة عداد الذكر"
    static var description = IntentDescription("يزيد عداد الذكر الحالي داخل ويدجيت سُكون.")

    func perform() async throws -> some IntentResult {
        SukoonStore.shared.mutate { state in
            state.zekrCount += 1
        }
        return .result()
    }
}

// MARK: - Cycle to Next Zekr
struct NextZekrIntent: AppIntent {
    static var title: LocalizedStringResource = "الذكر التالي"
    static var description = IntentDescription("ينتقل إلى الذكر التالي ويصفّر العداد.")

    func perform() async throws -> some IntentResult {
        SukoonStore.shared.mutate { state in
            state.zekrIndex = (state.zekrIndex + 1) % SukoonContent.azkar.count
            state.zekrCount = 0
        }
        return .result()
    }
}

// MARK: - Cycle Daily Quote from Widget
struct CycleQuoteIntent: AppIntent {
    static var title: LocalizedStringResource = "تبديل عبارة اليوم"
    static var description = IntentDescription("يعرض الاقتباس التالي داخل ويدجيت الصور والاقتباسات.")

    func perform() async throws -> some IntentResult {
        SukoonStore.shared.mutate { state in
            state.customQuote = ""
            state.quoteIndex = (state.quoteIndex + 1) % SukoonContent.quotes.count
        }
        return .result()
    }
}

// MARK: - Toggle To-Do Task directly from Widget
struct ToggleTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "إنجاز مهمة"
    static var description = IntentDescription("يغيّر حالة المهمة بين منجزة وغير منجزة.")

    @Parameter(title: "Task ID")
    var taskID: String

    init() {
        self.taskID = ""
    }

    init(taskID: UUID) {
        self.taskID = taskID.uuidString
    }

    func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: taskID) else { return .result() }
        SukoonStore.shared.mutate { state in
            if let idx = state.tasks.firstIndex(where: { $0.id == uuid }) {
                state.tasks[idx].isDone.toggle()
            }
        }
        return .result()
    }
}
