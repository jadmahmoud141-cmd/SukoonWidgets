import SwiftUI

@main
struct SukoonApp: App {
    @StateObject private var vm = SukoonViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
                .preferredColorScheme(.dark)
                .tint(vm.state.accent.color)
                .environment(\.layoutDirection, vm.state.language.layoutDirection)
                .environment(\.locale, vm.state.language.locale)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        vm.refreshFromSharedStore()
                    }
                }
        }
    }
}
