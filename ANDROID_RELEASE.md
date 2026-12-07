# تجهيز خادم لـ Google Play

## حساب الجمعية

- سجّل في Play Console بحساب **Organization** باسم الجمعية بعد وصول رقم D‑U‑N‑S. استخدم الاسم القانوني والعنوان المطابقين لسجل Dun & Bradstreet.
- معرّف Android المضبوط في المشروع هو `sa.org.masajidmuzahimiyah.khadem`. إذا سبق إنشاء إصدار لخادم في Play Console، تحقّق أولًا من معرّف الحزمة المسجّل ومفتاح الرفع المرتبط به.

## إنشاء مفتاح الرفع من PowerShell

من جذر المشروع، نفّذ الأمر مرة واحدة للإصدار الأول. إذا كان لدى الجمعية مفتاح رفع للتطبيق، استخدم المفتاح الموجود. شغّل `keytool` من الـJDK الذي يعرضه `flutter doctor -v` إذا كان الأمر غير معروف في التيرمنال.

```powershell
keytool -genkeypair -v -keystore "$env:USERPROFILE\khadem-upload.jks" -storetype JKS -alias khadem-upload -keyalg RSA -keysize 2048 -validity 10000
```

أنشئ `android/key.properties` على جهاز البناء وأضف القيم الفعلية. استخدم شرطات `/` في مسار Windows.

```properties
storeFile=C:/Users/YourName/khadem-upload.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=khadem-upload
keyPassword=YOUR_KEY_PASSWORD
```

احفظ المفتاح وكلمات مروره في مكان آمن تتحكم فيه الجمعية. `.gitignore` يستثني `key.properties` وملفات `.jks` و`.keystore`.

## بناء الإصدار والاختبار الداخلي

يضبط Gradle مستوى الاستهداف على Android API 36 كحد أدنى، مع الاستفادة من أي مستوى أحدث يوفّره إصدار Flutter المستخدم.

جهّز ملف `release-config.json` باستخدام [إعداد الإصدار](README.md#إعداد-إصدار-المتجر) وشغّل الخطوات التالية بالترتيب. نفّذ البناء بعد نجاح فحص الإعداد.

```powershell
flutter pub get --enforce-lockfile
dart tool/check_release_config.dart release-config.json
flutter build appbundle --release --no-pub --dart-define-from-file=release-config.json
```

- ملف الرفع هو `build/app/outputs/bundle/release/app-release.aab`. ارفع الملف إلى **Internal testing** في Play Console وفعّل **Play App Signing** عند إعداد أول إصدار.
- للتجربة المباشرة على الجهاز استخدم `flutter run` أو `flutter build apk --debug`. نسخة **release** تحتاج إعداد مفتاح الرفع.
- راجع تسجيل الدخول، الخريطة، إرسال طلب خدمة وتوثيق أكثر من بند على النسخة المثبّتة من Google Play. زِد `versionCode` لكل إصدار تالٍ.

## صفحة خادم والمراجعة

**اسم التطبيق**

خادم

**الوصف المختصر**

دليل المساجد واحتياجاتها، وطلبات الخدمة وتوثيق الموجودات للمشرفين.

**الوصف الكامل المقترح**

خادم تطبيق لجمعية العناية بالمساجد بمحافظة المزاحمية. يتيح استعراض المساجد على الخريطة والاطلاع على تفاصيلها واحتياجاتها. ويمكن للمشرفين إرسال طلبات الخدمة، ومتابعة الطلبات، وتوثيق الموجودات بالصور ومراجعة سجل التوثيق.

جهّز أيقونة المتجر ولقطات الهاتف. أكمل **App access** بحساب مراجعة اختباري يستطيع دخول مسارات المشرف. طابق إجابات **Data safety** مع البيانات التي يجمعها التطبيق والخادم ومكتباته فعلًا، وأرفق رابط سياسة الخصوصية المعتمد. بعد نجاح الاختبار الداخلي جهّز طلب مراجعة الإصدار بحسب المسارات المتاحة للحساب.

[متطلبات حساب Play Console](https://support.google.com/googleplay/android-developer/answer/13634885) · [بناء Android في Flutter](https://docs.flutter.dev/deployment/android) · [بيانات الأمان في Google Play](https://support.google.com/googleplay/android-developer/answer/10787469)
