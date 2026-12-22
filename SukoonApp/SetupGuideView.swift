import SwiftUI

struct SetupGuideView: View {
    @EnvironmentObject private var vm: SukoonViewModel
    private var isAr: Bool { vm.state.language.isArabic }

    var body: some View {
        NavigationStack {
            List {
                Section(isAr ? "إضافة ويدجيت للشاشة الرئيسية" : "Add to Home Screen") {
                    stepRow(1, isAr ? "اضغط ضغطة مطولة على مساحة فاضية في شاشة الآيفون." : "Press and hold an empty area on your Home Screen.")
                    stepRow(2, isAr ? "اضغط Edit ← Add Widget (أو علامة + فوق)." : "Tap Edit → Add Widget (or the + button).")
                    stepRow(3, isAr ? "ابحث عن «سُكون» واختر الويدجيت والمقاس المناسب." : "Search for Sukoon and pick your widget size.")
                }

                Section(isAr ? "إضافة لشاشة القفل (Lock Screen)" : "Add to Lock Screen") {
                    stepRow(1, isAr ? "اضغط ضغطة مطولة على شاشة القفل ← Customize." : "Long-press your Lock Screen and tap Customize.")
                    stepRow(2, isAr ? "اختر المساحة أعلى أو أسفل الساعة وأضف ويدجيت سُكون." : "Tap the widget area above or below the clock and select Sukoon.")
                }

                Section(isAr ? "وضع StandBy الليلي" : "StandBy Mode") {
                    Text(isAr
                         ? "وصّل الآيفون بالشاحن وخليه بالعرض في مكان ثابت، واسحب لاختيار ويدجيت الساعة والصلاة من سُكون."
                         : "Plug in your iPhone in landscape orientation, then swipe to add Sukoon Clock or Prayer widgets.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.sukoonTextSecondary)
                }

                Section(isAr ? "نصيحة للستايل الدارك مينيمال" : "Minimal Dark Tip") {
                    Text(isAr
                         ? "اختر خلفية داكنة هادية، وفعّل الأيقونات بحجم Large من إعدادات الشاشة الرئيسية عشان تختفي الأسماء ويطلع الشكل متناسق جداً."
                         : "Use a calm dark wallpaper and switch Home Screen icons to Large to hide labels for a super clean look.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.sukoonTextSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.sukoonBg.ignoresSafeArea())
            .navigationTitle(isAr ? "دليل التثبيت" : "Setup Guide")
        }
    }

    private func stepRow(_ num: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(num)")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.black)
                .frame(width: 22, height: 22)
                .background(vm.state.accent.color, in: Circle())
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Color.sukoonTextPrimary)
        }
        .padding(.vertical, 2)
    }
}
