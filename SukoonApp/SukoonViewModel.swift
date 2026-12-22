import SwiftUI
import UIKit

@MainActor
final class SukoonViewModel: ObservableObject {
    @Published var state: SukoonState {
        didSet {
            guard !isBootstrapping else { return }
            SukoonStore.shared.save(state, reloadWidgets: true)
        }
    }
    @Published var customPhoto: UIImage?

    private var isBootstrapping = true

    init() {
        self.state = SukoonStore.shared.load()
        self.customPhoto = SukoonStore.shared.loadCustomPhoto()
        self.isBootstrapping = false
    }

    func refreshFromSharedStore() {
        isBootstrapping = true
        state = SukoonStore.shared.load()
        customPhoto = SukoonStore.shared.loadCustomPhoto()
        isBootstrapping = false
    }

    func setCustomPhoto(_ image: UIImage) {
        if SukoonStore.shared.saveCustomPhoto(image) {
            customPhoto = image
            refreshFromSharedStore()
        }
    }

    func clearCustomPhoto() {
        SukoonStore.shared.removeCustomPhoto()
        customPhoto = nil
        refreshFromSharedStore()
    }

    func addTask(_ title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        state.tasks.insert(SukoonTask(title: trimmed, isDone: false), at: 0)
    }

    func toggleTask(_ id: UUID) {
        guard let idx = state.tasks.firstIndex(where: { $0.id == id }) else { return }
        state.tasks[idx].isDone.toggle()
    }

    func deleteTask(_ id: UUID) {
        state.tasks.removeAll(where: { $0.id == id })
    }

    func nextZekr() {
        state.zekrIndex = (state.zekrIndex + 1) % SukoonContent.azkar.count
        state.zekrCount = 0
    }

    func incrementZekr() {
        state.zekrCount += 1
    }

    func resetZekr() {
        state.zekrCount = 0
    }

    func cycleQuote() {
        state.customQuote = ""
        state.quoteIndex = (state.quoteIndex + 1) % SukoonContent.quotes.count
    }

    func cycleClockStyle() {
        let styles = SukoonClockStyle.allCases
        let idx = styles.firstIndex(of: state.clockStyle) ?? 0
        state.clockStyle = styles[(idx + 1) % styles.count]
    }
}
