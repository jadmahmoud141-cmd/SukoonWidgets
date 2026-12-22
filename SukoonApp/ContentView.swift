import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var vm: SukoonViewModel

    private var isAr: Bool { vm.state.language.isArabic }

    var body: some View {
        TabView {
            HomePreviewView()
                .tabItem {
                    Label(isAr ? "المعرض" : "Preview", systemImage: "square.grid.2x2")
                }

            ThemeSettingsView()
                .tabItem {
                    Label(isAr ? "المظهر" : "Theme", systemImage: "paintpalette")
                }

            ContentEditorView()
                .tabItem {
                    Label(isAr ? "المحتوى" : "Content", systemImage: "slider.horizontal.3")
                }

            SetupGuideView()
                .tabItem {
                    Label(isAr ? "التثبيت" : "Guide", systemImage: "sparkles")
                }
        }
        .background(Color.sukoonBg.ignoresSafeArea())
    }
}
