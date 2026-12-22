import SwiftUI

struct ThemeSettingsView: View {
    @EnvironmentObject private var vm: SukoonViewModel

    private var isAr: Bool { vm.state.language.isArabic }

    var body: some View {
        NavigationStack {
            Form {
                Section(isAr ? "اللغة" : "Language") {
                    Picker(isAr ? "لغة الويدجيت" : "Widget Language", selection: $vm.state.language) {
                        ForEach(SukoonLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(isAr ? "اللون المميز" : "Accent Tone") {
                    HStack(spacing: 14) {
                        ForEach(SukoonAccent.allCases) { item in
                            let selected = vm.state.accent == item
                            Button {
                                vm.state.accent = item
                            } label: {
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(item.color)
                                        .frame(width: 34, height: 34)
                                        .overlay(
                                            Circle()
                                                .stroke(selected ? Color.white : Color.clear, lineWidth: 2.5)
                                                .padding(-3)
                                        )
                                    Text(item.displayName(isArabic: isAr))
                                        .font(.system(size: 10))
                                        .foregroundStyle(selected ? Color.sukoonTextPrimary : Color.sukoonTextMuted)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section(isAr ? "خامة الويدجيت" : "Card Surface") {
                    Picker(isAr ? "الخامة" : "Surface", selection: $vm.state.surface) {
                        ForEach(SukoonSurface.allCases) { surface in
                            Text(surface.displayName(isArabic: isAr)).tag(surface)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(isAr ? "نعومة الحواف" : "Corner Radius")
                            Spacer()
                            Text("\(Int(vm.state.cornerRadius)) pt")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $vm.state.cornerRadius, in: 12...30, step: 1)
                    }
                }

                Section(isAr ? "إعدادات الساعة" : "Clock Style") {
                    Picker(isAr ? "نمط الساعة" : "Style", selection: $vm.state.clockStyle) {
                        ForEach(SukoonClockStyle.allCases) { style in
                            Text(style.displayName(isArabic: isAr)).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle(isAr ? "نظام 24 ساعة" : "24-Hour Format", isOn: $vm.state.use24Hour)
                    Toggle(isAr ? "إظهار الثواني والتاريخ الهجري" : "Show Seconds & Hijri Date", isOn: $vm.state.showSecondsAndHijri)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.sukoonBg.ignoresSafeArea())
            .navigationTitle(isAr ? "المظهر" : "Theme")
        }
    }
}
