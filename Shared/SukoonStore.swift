import Foundation
import UIKit
import WidgetKit

// MARK: - App Group Store (Shared between Companion App & Widget Extension)
final class SukoonStore {
    static let shared = SukoonStore()

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {
        self.defaults = UserDefaults(suiteName: SukoonConstants.appGroupID) ?? .standard
    }

    func load() -> SukoonState {
        guard let data = defaults.data(forKey: SukoonConstants.stateKey),
              let state = try? decoder.decode(SukoonState.self, from: data) else {
            return SukoonState()
        }
        return state
    }

    func save(_ state: SukoonState, reloadWidgets: Bool = true) {
        if let data = try? encoder.encode(state) {
            defaults.set(data, forKey: SukoonConstants.stateKey)
        }
        if reloadWidgets {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    @discardableResult
    func mutate(_ transform: (inout SukoonState) -> Void, reloadWidgets: Bool = true) -> SukoonState {
        var current = load()
        transform(&current)
        save(current, reloadWidgets: reloadWidgets)
        return current
    }

    // MARK: - Custom Photo Persistence in Shared App Group Container
    private var photoURL: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: SukoonConstants.appGroupID)?
            .appendingPathComponent(SukoonConstants.customPhotoFilename)
    }

    func saveCustomPhoto(_ image: UIImage) -> Bool {
        guard let url = photoURL else { return false }
        // Downscale so WidgetKit stays well under memory limits
        let resized = resizeForWidget(image: image, maxDimension: 1080)
        guard let jpegData = resized.jpegData(compressionQuality: 0.78) else { return false }
        do {
            try jpegData.write(to: url, options: .atomic)
            mutate { $0.hasCustomPhoto = true }
            return true
        } catch {
            return false
        }
    }

    func loadCustomPhoto() -> UIImage? {
        guard let url = photoURL,
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return UIImage(data: data)
    }

    func removeCustomPhoto() {
        if let url = photoURL {
            try? FileManager.default.removeItem(at: url)
        }
        mutate { $0.hasCustomPhoto = false }
    }

    private func resizeForWidget(image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension, maxSide > 0 else { return image }
        let ratio = maxDimension / maxSide
        let target = CGSize(width: size.width * ratio, height: size.height * ratio)
        let renderer = UIGraphicsImageRenderer(size: target)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}

enum SukoonDeviceInfo {
    static func batteryPercent() -> Int {
        #if os(iOS)
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        if level < 0 { return 82 } // Simulator fallback
        return Int((level * 100).rounded())
        #else
        return 82
        #endif
    }
}
