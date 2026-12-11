# LOVE MATCH — مشروع Flutter مبدئي

هذا مستودع بداية قابل للتشغيل بعد ربط Firebase. يحتوي على:
- تسجيل بالبريد وكلمة المرور.
- ملف مستخدم أساسي واختيار ذكر/أنثى وتاريخ ميلاد.
- شاشة اكتشاف وإرسال Like.
- شاشة المطابقات والمحادثة.
- طلب مكالمة صوتية/مرئية بعد Match عبر Cloud Function.
- قواعد Firestore وStorage كبداية.

## مهم قبل النشر
هذه نسخة MVP تعليمية وليست جاهزة للإطلاق العام. تاريخ الميلاد المدخل ذاتياً لا يثبت العمر قانونياً. قبل الإطلاق، أضف مزود تحقق عمر مناسباً، ومراجعة بلاغات، وحظر متبادل فعالاً، وسياسة خصوصية وشروط استخدام، وحذف الحساب والبيانات، وتحديد معدل الطلبات ومكافحة الحسابات الوهمية. يجب أيضاً مراجعة قواعد الأمان واختبارها.

## المتطلبات
- Flutter SDK حديث
- Android Studio أو Xcode (لبناء iOS تحتاج macOS وXcode)
- Node.js 20 وFirebase CLI
- حساب Firebase

## 1) إنشاء مشروع Firebase
1. أنشئ مشروعاً في Firebase Console.
2. فعّل Authentication ثم Email/Password.
3. أنشئ Cloud Firestore.
4. فعّل Storage.
5. ثبّت الأدوات:
   `npm install -g firebase-tools`
   `dart pub global activate flutterfire_cli`
6. سجّل الدخول:
   `firebase login`
7. من مجلد المشروع شغّل:
   `flutterfire configure`
   اختر Android وiOS. سيُنشئ الأمر `lib/firebase_options.dart` (في هذه النسخة main.dart يستخدم initializeApp الافتراضي؛ الأفضل تعديل main.dart لاستخدام DefaultFirebaseOptions.currentPlatform بعد إنشاء الملف).

## 2) تثبيت وتشغيل Flutter
من مجلد المشروع:
```bash
flutter pub get
flutter run
```

## 3) نشر قواعد Firebase والوظائف
```bash
firebase use --add
firebase deploy --only firestore:rules,storage
cd functions
npm install
cd ..
firebase deploy --only functions
```
قد تحتاج إلى تفعيل خطة Blaze لبعض خدمات Cloud Functions أو الاستخدامات الإنتاجية، وفق متطلبات Firebase الحالية.

## 4) مكالمات الصوت والفيديو
الزر الحالي يرسل طلب مكالمة موثّقاً إلى Cloud Function، لكنه لا ينشئ بثاً صوتياً/مرئياً بعد. لإكمال الاتصال:
- اختر Agora أو LiveKit.
- أنشئ Cloud Function لإصدار access token قصير العمر بعد التحقق من Match.
- أضف SDK الخاص بالمزود في Flutter.
- نفّذ شاشة اتصال وارد/صادر، قبول/رفض، إنهاء، أذونات الميكروفون والكاميرا، وإشعارات المكالمات.
- لا تضع App ID secret أو مفاتيح الخادم داخل تطبيق الهاتف.

## 5) تحسينات لازمة قبل النشر
- تحقق عمر موثوق ومناسب للبلدان المستهدفة؛ لا تعتمد على تاريخ الميلاد وحده.
- لا تعرض ملفات المستخدمين لكل المستخدمين في الإنتاج؛ أضف ضوابط اكتشاف وحدوداً وحقولاً عامة منفصلة.
- أضف حظر/إبلاغ فعلياً من الواجهة والـ backend.
- أضف حذف الحساب والبيانات وتصديرها عند الحاجة.
- أضف سياسات منع الإساءة والرسائل المزعجة ومراجعة المحتوى.
- اختبر Firestore Rules باستخدام Emulator Suite.
- أضف صور الملفات الشخصية وتعديل الملف والبحث والفلاتر والإشعارات.
- أضف فهرس Firestore للاستعلامات عند طلب Firebase ذلك.

## هيكل المشروع
```text
lib/
  main.dart
  models/app_user.dart
  services/backend.dart
  screens/
    auth_screen.dart
    home_screen.dart
    discover_screen.dart
    matches_screen.dart
    chat_screen.dart
    profile_screen.dart
functions/
  index.js
  package.json
firestore.rules
storage.rules
firebase.json
```
