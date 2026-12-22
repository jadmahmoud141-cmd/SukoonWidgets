import SwiftUI
import PhotosUI

struct ContentEditorView: View {
    @EnvironmentObject private var vm: SukoonViewModel
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var newTaskTitle = ""
    @State private var tempText = ""

    private var isAr: Bool { vm.state.language.isArabic }

    var body: some View {
        NavigationStack {
            Form {
                // Prayer & Azkar
                Section(isAr ? "مواقيت الصلاة والأذكار" : "Prayer Times & Azkar") {
                    Picker(isAr ? "المدينة" : "City", selection: $vm.state.cityID) {
                        ForEach(SukoonCity.egyptCities) { city in
                            Text(city.displayName(isArabic: isAr)).tag(city.id)
                        }
                    }

                    HStack {
                        Text(vm.state.activeZekrText)
                            .lineLimit(1)
                        Spacer()
                        Text("\(vm.state.zekrCount)")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(vm.state.accent.color)
                    }

                    HStack(spacing: 12) {
                        Button(isAr ? "الذكر التالي" : "Next Zekr") { vm.nextZekr() }
                            .buttonStyle(.bordered)
                        Button(isAr ? "تصفير العداد" : "Reset Count", role: .destructive) { vm.resetZekr() }
                            .buttonStyle(.bordered)
                    }
                }

                // Photo & Quotes
                Section(isAr ? "الصور والاقتباسات" : "Photo & Quotes") {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(isAr ? "اختيار صورة من الألبوم" : "Choose Photo from Library", systemImage: "photo.on.rectangle")
                    }

                    if vm.customPhoto != nil {
                        Button(isAr ? "إزالة الصورة واستخدام خلفية فنية" : "Remove Custom Photo", role: .destructive) {
                            vm.clearCustomPhoto()
                        }
                    }

                    Picker(isAr ? "الخلفية الفنية" : "Art Backdrop", selection: $vm.state.artTheme) {
                        ForEach(SukoonArtTheme.allCases) { theme in
                            Text(theme.displayName(isArabic: isAr)).tag(theme)
                        }
                    }

                    TextField(isAr ? "اكتب عبارة خاصة بك (اختياري)" : "Custom quote (optional)", text: $vm.state.customQuote)
                }

                // Weather Override (optional)
                Section(isAr ? "الطقس (قابل للتعديل يدوياً)" : "Weather (Optional Override)") {
                    HStack {
                        Text(isAr ? "درجة الحرارة °C" : "Temperature °C")
                        Spacer()
                        TextField("\(vm.state.city.defaultTempC)", text: $tempText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                            .onChange(of: tempText) { _, val in
                                vm.state.customTempC = Int(val)
                            }
                    }
                }

                // Tasks
                Section(isAr ? "مهام اليوم (To-Do)" : "Today's Tasks") {
                    HStack {
                        TextField(isAr ? "مهمة جديدة..." : "New task...", text: $newTaskTitle)
                            .onSubmit {
                                vm.addTask(newTaskTitle)
                                newTaskTitle = ""
                            }
                        Button {
                            vm.addTask(newTaskTitle)
                            newTaskTitle = ""
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                        }
                    }

                    ForEach(vm.state.tasks) { task in
                        HStack {
                            Button {
                                vm.toggleTask(task.id)
                            } label: {
                                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(task.isDone ? vm.state.accent.color : Color.sukoonTextMuted)
                            }
                            .buttonStyle(.plain)

                            Text(task.title)
                                .strikethrough(task.isDone)
                                .foregroundStyle(task.isDone ? Color.sukoonTextMuted : Color.sukoonTextPrimary)
                            Spacer()
                        }
                    }
                    .onDelete { indexSet in
                        for idx in indexSet {
                            vm.deleteTask(vm.state.tasks[idx].id)
                        }
                    }
                }

                // Countdown
                Section(isAr ? "العدّ التنازلي" : "Countdown Event") {
                    TextField(isAr ? "اسم المناسبة" : "Event Title", text: $vm.state.eventTitle)
                    DatePicker(isAr ? "التاريخ" : "Target Date", selection: $vm.state.eventDate, displayedComponents: .date)

                    HStack(spacing: 8) {
                        Button(isAr ? "السنة الجديدة" : "New Year") {
                            vm.state.eventTitle = isAr ? "بداية السنة الجديدة" : "New Year"
                            vm.state.eventDate = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1)) ?? Date()
                            vm.state.eventCreatedAt = Date().addingTimeInterval(-86400 * 20)
                        }
                        .buttonStyle(.bordered)

                        Button(isAr ? "رمضان ٢٠٢٧" : "Ramadan 2027") {
                            vm.state.eventTitle = isAr ? "شهر رمضان المبارك" : "Ramadan"
                            vm.state.eventDate = Calendar.current.date(from: DateComponents(year: 2027, month: 2, day: 8)) ?? Date()
                            vm.state.eventCreatedAt = Date()
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.sukoonBg.ignoresSafeArea())
            .navigationTitle(isAr ? "المحتوى" : "Content")
            .onAppear {
                if let custom = vm.state.customTempC {
                    tempText = "\(custom)"
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        vm.setCustomPhoto(image)
                    }
                }
            }
        }
    }
}
