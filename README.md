# سُكون (Sukoon) — تطبيق ويدجيت آيفون دارك ومينيمال

تطبيق iOS مبني بـ **SwiftUI + WidgetKit + AppIntents** (يدعم iOS 17 فما فوق، وجاهز لـ iOS 18 و iOS 26)، ويضم 5 ويدجيتس متكاملة بتصميم دارك مود هادي وشيك:

1. **الساعة والتاريخ (`ClockDateWidget`)**: رقمي / فليب (Flip) / عقارب، مع التاريخ الميلادي والهجري (شاشة رئيسية + شاشة قفل + StandBy).
2. **مواقيت الصلاة والأذكار (`PrayerAzkarWidget`)**: حساب فلكي **أوفلاين** بتوقيت مدينتك في مصر (هيئة المساحة المصرية)، مع شريط تقدّم للصلاة القادمة وعدّاد أذكار تفاعلي بضغطة مباشرة.
3. **صور مخصصة واقتباسات (`PhotoQuoteWidget`)**: اختيار صورة من ألبومك أو خلفيات داكنة فنية مع تبديل العبارة اليومية بضغطة.
4. **الطقس والبطارية والتقويم والمهام (`DashboardWidget`)**: درجة الحرارة، نسبة بطارية الآيفون الحقيقية، شريط تقويم الأسبوع، ومهام To-Do تفاعلية.
5. **العدّ التنازلي (`CountdownWidget`)**: حلقة تقدّم بسيطة لمتابعة الأيام المتبقية لمناسباتك المهمة (شاشة رئيسية + شاشة قفل).

## هيكل المشروع
- `Shared/`: الموديلات، الثيم، الألوان، `SukoonStore` (مشاركة البيانات عبر App Group)، حاسبة مواقيت الصلاة، الـ `AppIntents` التفاعلية، ومكوّنات SwiftUI المشتركة.
- `SukoonWidgetsExtension/`: الـ 5 ويدجيتس + `SukoonWidgetsBundle`.
- `SukoonApp/`: التطبيق المرافق (المعرض الحي، المظهر، المحتوى، دليل التثبيت).
- `project.yml`: ملف **XcodeGen** لتوليد ملف `.xcodeproj` نظيف بضغطة واحدة.
- `.github/workflows/ios-build.yml`: فحص بناء تلقائي على سيرفرات GitHub macOS.

## طريقة التشغيل على Mac + Xcode
1. ثبّت **XcodeGen** (مرة واحدة فقط):
   ```bash
   brew install xcodegen
   ```
2. ادخل مجلد المشروع وشغّل:
   ```bash
   xcodegen generate
   open SukoonWidgets.xcodeproj
   ```
3. داخل Xcode، في تبويب **Signing & Capabilities** لكل من:
   - `SukoonApp`
   - `SukoonWidgetsExtension`
   اختَر الـ **Team** الخاص بحساب Apple ID بتاعك، وتأكد من تفعيل **App Groups** بنفس المعرّف:
   `group.com.sukoon.widgets`
   *(لو غيّرت الـ Bundle ID، غيّر `appGroupID` في `Shared/SukoonTheme.swift` وملفي `.entitlements` بنفس الاسم).*
4. وصّل الآيفون واضغط **Run ▶**!

## نصيحة
تقدر ترفع المشروع على GitHub، والملف `.github/workflows/ios-build.yml` هيشغّل Xcode تلقائي ويتأكد إن كل الملفات بتتجمّع بدون أي أخطاء.
