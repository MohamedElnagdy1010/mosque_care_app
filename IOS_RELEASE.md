# نشر خادم على App Store

## تجربة iPhone من Windows

من GitHub افتح **Actions → Khadem iPhone Simulator → Run workflow** بعد إضافة ملف الـworkflow إلى الفرع الافتراضي، ثم اختر الفرع الذي يحتوي على التعديلات. تُبنى نسخة Simulator على macOS، وتُفتح على iPhone افتراضي. لقطة أول شاشة تظهر في `khadem-iphone-qa` بعد نجاح التشغيل.

في TestFlight، اختبر على iPhone فعلي بحساب مشرف اختباري. افتح التطبيق كزائر ثم جرّب تسجيل الدخول والخروج. راجع الرئيسية والتنقل والخريطة، وافتح مسجدًا من علامة على الخريطة. سجّل طلب خدمة ثم وثّق مجموعة فيها عدة بنود. تحقق من رفع صور الكاميرا والمكتبة وعرض كل صورة تحت بندها بعد فتح سجل التوثيق. أعد التجربة بحجم خط كبير وأثناء انقطاع الاتصال. اختبر على iPad بالوضعين الرأسي والأفقي والتقط صور المتجر للأجهزة المستهدفة.

## النسخة الموقّعة

1. سجّل في Apple Developer Program باسم الجمعية عبر الممثل المخوّل. جهّز بيانات المؤسسة ورقم D‑U‑N‑S للتسجيل المؤسسي.
2. سجّل معرّف iOS `sa.org.masajidmuzahimiyah.khadem` باسم الجمعية، ثم أنشئ سجل «خادم» لنفس المعرّف في App Store Connect. طابِق المعرّف مع أي سجل موجود قبل إصدار شهادة التوزيع.
3. استخدم macOS مستضافًا بتجهيز Xcode وiOS SDK الموافقين لمتطلبات Apple وقت الرفع. اضبط Team ID وتوقيع Apple Distribution وملف App Store provisioning. ضع مفاتيح التوقيع والرفع في مخزن الأسرار للخدمة المستخدمة.
4. جهّز `release-config.json` وفق [إعداد الإصدار](README.md#إعداد-إصدار-المتجر). شغّل `dart tool/check_release_config.dart release-config.json` ثم `flutter build ipa --release --dart-define-from-file=release-config.json` بعد تهيئة التوقيع. ارفع الـIPA إلى App Store Connect وابدأ TestFlight.
5. جهّز الأوصاف واللقطات وبيانات الدعم، ورابط سياسة الخصوصية المعتمد داخل التطبيق وفي App Store Connect. راجع إفصاحات App Privacy مع مالك الـAPI وفق البيانات التي يجمعها التطبيق فعلًا، ومنها بيانات المشرف وصور التوثيق ومواقع المساجد. جهّز حساب مراجعة يفتح طلب الخدمة وتوثيق الموجودات، ومسجدًا اختباريًا صالحًا للإرسال.
6. راجع مسار التبرع الخارجي مع إرشادات Apple للجمعيات قبل الإرسال، وأضف شرح الرابط الخارجي في ملاحظات المراجعة.

[متطلبات Apple Developer Program](https://developer.apple.com/program/enroll/) · [رفع Build إلى App Store Connect](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/) · [إرشادات App Review](https://developer.apple.com/app-store/review/guidelines/)
