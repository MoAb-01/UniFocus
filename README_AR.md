<div align="center">

  <img src="assets/images/unifocus_logo_white.png" alt="UniFocus Logo" width="180" style="border-radius: 14px;" />

  # UniFocus
  **تطبيق الحياة الأكاديمية والإنتاجية الاجتماعية**

  <p>
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License" /></a>
    <a href="https://flutter.dev"><img src="https://img.shields.io/badge/framework-Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" /></a>
    <a href="https://dart.dev"><img src="https://img.shields.io/badge/language-Dart-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" /></a>
    <img src="https://img.shields.io/badge/platforms-Android%20%C2%B7%20iOS-4CAF50?style=flat-square" alt="Platforms" />
    <a href="https://firebase.google.com"><img src="https://img.shields.io/badge/backend-Google%20Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase" /></a>
    <a href="https://livekit.io"><img src="https://img.shields.io/badge/voice-LiveKit%20WebRTC-000000?style=flat-square&logo=webrtc&logoColor=white" alt="LiveKit WebRTC" /></a>
  </p>

  <p>
    <a href="https://github.com/MoAb-01/unifocus/releases/latest">
      <img src="https://img.shields.io/badge/Download_Latest_APK-v1.0.0_Beta-2ea44f?style=for-the-badge&logo=android&logoColor=white" alt="تحميل ملف APK للأندرويد" />
    </a>
  </p>

  <p align="center">
    <a href="README.md">Türkçe</a> • <a href="README_EN.md">English</a> • <b>العربية</b>
  </p>

  <p>
    <a href="#user-perspective">منظور المستخدم</a> •
    <a href="#tech-stack">التقنيات المستخدمة</a> •
    <a href="#room-engine">محرك مساحة العمل 2.5D</a> •
    <a href="#academic-engine">المحرك الأكاديمي</a> •
    <a href="#gamification">التلعيب والألعاب</a> •
    <a href="#performance">اختبارات الأداء والضغط</a> •
    <a href="#documentation">التوثيق التقني</a>
  </p>

</div>

---

## 🎯 منظور المستخدم <a id="user-perspective"></a>

يجمع UniFocus بين متابعة المسار الدراسي وإدارة المهام اليومية وبيئة الدراسة الجماعية التفاعلية في منصة تعاونية متكاملة لطلاب الجامعات والمدارس.

### 1. لطلاب الجامعات
- **متابعة أكاديمية شاملة:** تتبّع تقدمك نحو التخرج وتحليلاتك الدراسية عبر إدخال مقرراتك الحالية ومعدلك التراكمي وساعات ECTS المنجزة دون الحاجة لإعادة الحساب يدوياً كل فصل.
- **دعم التخصص المزدوج والفرعي:** تابع مناهج تخصصك الرئيسي والفرعي في آن واحد بسلاسة تامة.
- **التوافق مع أنظمة التقييم المختلفة:** مرونة تامة مع مقاييس الدرجات الحرفية وحسابات النقاط الخاصة بمختلف الجامعات.
- **لوحات الصدارة الجامعية:** تنافس إيجابياً مع زملائك في الحرم الجامعي استناداً إلى ساعات الدراسة الفعلية والأهداف المنجزة.

### 2. لطلاب المدارس
- **تخصيص المواد الدراسية:** حدد موادك والمرحلة الدراسية والمدرسة بكل سهولة.
- **تصنيفات تفاعلية:** قارن ساعات دراستك بانتظام مع زملائك في مدرستك والمدارس الأخرى.

### 3. مميزات أساسية لكافة الطلاب
- **مؤقتات تركيز متقدمة:** جلسات بومودورو قابلة للتخصيص لبناء عادات دراسة عميقة ومنتظمة.
- **إدارة المهام ذات الأولوية:** نظّم واجباتك ومشاريعك واستعدادك للاختبارات وفق درجات الأهمية.
- **متابعة الالتزام اليومي (Streak):** حافظ على استمرارية الدراسة اليومية لتعزيز انضباطك الدراسي.

<div align="center">
  <img src="assets/screenshots/Focus_Timer.png" alt="الواجهة الرئيسية ومركز التركيز" width="260" style="border-radius: 14px;" />
  <p><i>الواجهة الرئيسية ومركز التركيز</i></p>
</div>

### 4. الدراسة الجماعية: مساحات دراسة افتراضية 2.5D
- **غرف دراسة حية:** اجمع زملاءك برمز غرفة مكون من 9 خانات (`XXX-XXX-XXX`) في غرفة دراسة تفاعلية مشتركة.
- **تفاعل بصري آني:** تعكس الشخصية الافتراضية حالتك الحالية فوراً، فإما تجلس على المكتب للدراسة أو تتجه نحو الباب عند أخذ استراحة.
- **استراحات جماعية ومحادثات صوتية:** عند إجماع أعضاء الغرفة على أخذ استراحة، ينتقل الجميع إلى صالة الاستراحة المتصلة صوتياً بتقنية WebRTC منخفضة التأخير.
- **قائمة تشغيل موسيقية متزامنة:** استمعوا معاً لموسيقى Lo-Fi هادئة متزامنة بدقة بالثواني مع إمكانية إضافة مقاطع جديدة لقائمة التشغيل.
- **ألعاب مصغرة أثناء الاستراحة:** أنعش ذهنك مع زملائك باختبارات سريعة، مسائل حسابية، بطاقات الذاكرة، وألغاز الكلمات.
- **مهام العناية بالصحة:** احصل على نقاط XP إضافية بإتمام عادات صحية كشرب الماء وإراحة العينين من شاشات الأجهزة.

<div align="center">
  <img src="assets/screenshots/Together_Lobby.png" alt="ردهة الانضمام للغرفة" width="250" style="border-radius: 14px; margin-right: 12px;" />
  <img src="assets/screenshots/arena_controls.png" alt="عناصر التحكم في الغرفة" width="250" style="border-radius: 14px;" />
  <p><i>الردهة وعناصر التحكم في الغرفة</i></p>
</div>

---

## 🛠️ التقنيات المستخدمة <a id="tech-stack"></a>

يعتمد UniFocus على إمكانيات الرسم المتجهي الأصلية في Flutter وبنية سحابية حديثة بدلاً من محركات الألعاب الخارجية الثقيلة:

| المجال | التقنية | سبب الاختيار |
| :--- | :--- | :--- |
| **الواجهة الأمامية** | **Flutter / Dart** | ترجمة أصلية عالية الأداء لنظامي Android و iOS من قاعدة شفرة برمجية واحدة. |
| **محرك الرسوم 2.5D** | **Flutter `CustomPainter` / Canvas أصلي** | رسم الغرفة الآيزومترية بمسارات رياضية متجهة بسرعة 60 إطاراً في الثانية دون محركات خارجية (Unity/Flame). |
| **إدارة الحالة** | **`ChangeNotifier` أصلي + تدفقات رد الفعل** | بنية تفاعلية أصلية تمنع تسريب الذاكرة وتضمن استقراراً فائقاً دون حزم خارجية. |
| **قاعدة البيانات والمزامنة** | **Google Cloud Firestore** | مزامنة فورية ثنائية الاتجاه لحجوزات المقاعد وحالة المستخدمين وقوائم المهام وتوقيت الموسيقى. |
| **المصادقة والأمان** | **Firebase Auth والرمز المزدوج (Dual-Token)** | حماية الجلسات باستخدام رموز وصول مؤقتة في الذاكرة ورموز تجديد آمنة دوارة. |
| **الصوت في الوقت الفعلي** | **LiveKit Cloud & WebRTC SFU** | محادثات صوتية جماعية فائقة السرعة مع دعم إلغاء الصدى عتادياً ورصد النشاط الصوتي (VAD). |
| **خادم الرموز (Token Server)** | **Render (Node.js)** | خدمة مصغرة للتحقق من هوية المستخدم وتوقيع مفاتيح LiveKit JWT المشفرة (تم اختبارها تحت ضغط 250 مستخدم بواسطة k6). |
| **حلقة مزامنة الموسيقى** | **خوارزمية الطابع الزمني للعميل** | فحص الفارق الزمني كل 5 ثوانٍ وتصحيح أي انحراف يتجاوز 3 ثوانٍ تلقائياً دون إعادة تشغيل الصوت. |

---

## 📐 محرك مساحة العمل ثنائية الأبعاد النصفية (2.5D) <a id="room-engine"></a>

تعتمد غرفة الدراسة على محرك رسم متجهي مخصص يعمل بمعادلات الإسقاط الدايمتري بنسبة 2:1:

$$\text{screenX} = \text{originX} + (x - y) \times \frac{\text{tileWidth}}{2}$$
$$\text{screenY} = \text{originY} + (x + y) \times \frac{\text{tileHeight}}{2} - z$$

- **الترتيب الديناميكي للعمق (Depth Sorting):** ترتيب العناصر في كل إطار لمنع التداخل البصري الخاطئ بين المكاتب والشخصيات:
  $$\text{depth} = (x + y) \times 100 + z$$
- **التوزيع الحتمي للمقاعد:** يتم إشغال المكاتب الستة بالترتيب الحتمي `[0, 3, 1, 4, 2, 5]` لضمان مسافة ممر واسعة ($\ge 100\text{px}$) بين الطلاب.
- **حركات إجرائية للمشي والتنفس:** استبدال ملفات الرسوم المتحركة المتتابعة بمعادلات جيبية ناعمة لحركة المشي وتذبذب التنفس أثناء الجلوس ($\pm 1.4\text{px}$).

<div align="center">
  <img src="assets/screenshots/room_active.png" alt="تصميم واجهة الغرفة" width="260" style="border-radius: 14px;" />
  <p><i>تصميم واجهة الغرفة</i></p>
</div>

---

## 📊 المحرك الأكاديمي وحساب المعدل التراكمي <a id="academic-engine"></a>

معادلة دقيقة تعتمد على أوزان ساعات ECTS وتغني الطالب عن إدخال كافة الفصول السابقة يدوياً:

$$\text{المعدل التراكمي} = \frac{(\text{baselineGpa} \times \text{baselineAkts}) + \sum (\text{وزن الدرجة} \times \text{ساعات المقرر})}{\text{baselineAkts} + \sum \text{ساعات المقررات المكتملة}}$$

*بالنسبة لطلاب السنة التحضيرية أو عند عدم رصد الدرجات، تكون قيمة `baselineGpa` فارغة (`null`) ويظهر في الواجهة **`لم تُسجَّل درجات`** بدلاً من قيمة `0.00` المضللة.*

<div align="center">
  <img src="assets/screenshots/academic_profile.png" alt="لوحة المتابعة الأكاديمية" width="260" style="border-radius: 14px;" />
  <p><i>لوحة المتابعة الأكاديمية</i></p>
</div>

---

## 🎮 التلعيب والألعاب المصغرة <a id="gamification"></a>

تُسجَّل نقاط الخبرة (XP) المكتسبة في التخزين السحابي باستخدام مفاتيح عمليات فريدة (`idempotencyKey`) لمنع التكرار والتلاعب:

| النشاط | نقاط XP المكتسبة |
| :--- | :---: |
| إكمال مهمة عادية | +10 XP |
| إكمال مهمة عالية الأولوية | +15 XP |
| التركيز لمدة 25–30 دقيقة | +25 XP |
| التركيز لمدة 50–60 دقيقة | +50 XP |
| التركيز العميق لأكثر من 90 دقيقة | +75 XP |
| مكافأة الهدف اليومي (4 جلسات) | +30 XP |
| جلسة دراسة جماعية | +25 XP |
| مكافأة استمرارية 7 أيام / 30 يوماً | +50 / +200 XP |

### ألعاب الاستراحة المتزامنة
1. **الاختبار السريع (Quick Quiz):** 3 جولات تنافسية سريعة في الثقافة الأكاديمية العامة.
2. **الرياضيات السريعة (Fast Math):** اختبار سرعة العمليات الحسابية والذهنية.
3. **تحدي الكلمات (Word Challenge):** تكوين كلمات وألغاز من حروف مبعثرة.
4. **تطابق الذاكرة (Memory Match):** تمرين بصري قصير لتذكر الأنماط والتسلسل.

<div align="center">
  <img src="assets/screenshots/streak_modal.png" alt="نافذة تسجيل الدخول اليومي" width="260" style="border-radius: 14px;" />
  <p><i>نافذة تسجيل الدخول اليومي</i></p>
</div>

---

## 🚀 اختبارات الأداء والضغط المتزامن (Concurrency & Load Testing) <a id="performance"></a>

تم إخضاع البنية التحتية لتطبيق UniFocus ومحرك المزامنة الحية لاختبارات أداء وضغط دقيقة لمحاكاة بيئات الاستخدام الكثيف:

### 1. اختبار ضغط خادم الرموز المصغر (`k6`)
تم اختبار خدمة توقيع رموز LiveKit المشفرة المبنية بلغة Node.js والمستضافة على منصة Render (`POST /getLiveKitToken`) باستخدام أداة **Grafana k6** عبر مسار تصاعدي وصل إلى **250 مستخدم افتراضي متزامن (VU)** عبر 15 غرفة دراسية افتراضية:

| مؤشر الأداء | الحد المطلوب | النتيجة المقاسة فعلياً | الحالة |
| :--- | :---: | :---: | :---: |
| **إجمالي الطلبات (HTTP Requests)** | — | **23,347 طلباً** (بمعدل 97 طلباً/ثانية) | ناجح |
| **نسبة نجاح الطلبات** | $> 99.00\%$ | **%100.00** (0 فشل من أصل 23,347) | **ممتاز** |
| **عمليات التحقق والتأكيد (Checks)** | %100 | **46,694 / 46,694 ناجحة** | **ممتاز** |
| **زمن الاستجابة $p(95)$** | $< 500\text{ ms}$ | **$260.34\text{ ms}$** | ناجح |
| **زمن الاستجابة $p(99)$** | $< 1000\text{ ms}$ | **$480.29\text{ ms}$** | ناجح |
| **متوسط زمن الاستجابة ($p50$)** | خط الأساس | **$230.83\text{ ms}$** | سليم ومستقر |

> **تحليل معالجة الخادم:** تحت ذروة التوقيع التشفيري (HMAC SHA-256)، أظهرت حلقة الأحداث (Event Loop) في Node.js استقراراً تاماً دون أي تأخير أو انسداد في المقابس الشبكية، مع الحفاظ على زمن استجابة سريع ودون أي طلب مفقود.

### 2. التحقق البرمجي من تزامن حالات Firestore (`Flutter Tests`)
تم التحقق من استقرار الغرف وتزامن البيانات المتعدد عبر حزم اختبارات Dart المؤتمتة:
- **توزيع المقاعد ومنع التداخل:** تم التحقق من خوارزمية التوزيع الحتمية `[0, 3, 1, 4, 2, 5]` لضمان مسافة فاصلة $\ge 100\text{px}$ بين المكاتب المتقابلة لمنع أي تداخل بصري بين الشخصيات.
- **التصويت الجماعي والتحول المتزامن:** أكدت الاختبارات أنه عند وصول نسبة طلب الاستراحة إلى $\ge \%50$، يتم تحديث حالة الغرفة وتحويل واجهة كافة الطلاب المتصلين في نفس الإطار البرمجي (Single Frame).
- **تصحيح انحراف التوقيت الصوتي:** أثبتت الاختبارات قدرة الخوارزمية المحلية على فحص الفارق الزمني كل 5 ثوانٍ وإعادة ضبط المزامنة تلقائياً عند تجاوز الفارق $\pm 3$ ثوانٍ دون انقطاع التشغيل.

---

## 📄 التوثيق التقني الكامل <a id="documentation"></a>

<p align="center">
  <a href="docs/UniFocus_Technical_Documentation.pdf"><img src="https://img.shields.io/badge/View-B71C1C?style=for-the-badge&logo=data:image/svg%2Bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0id2hpdGUiPjxwYXRoIGQ9Ik0xMiA0LjVDNyA0LjUgMi43MyA3LjYxIDEgMTJjMS43MyA0LjM5IDYgNy41IDExIDcuNXM5LjI3LTMuMTEgMTEtNy41Yy0xLjczLTQuMzktNi03LjUtMTEtNy41ek0xMiAxN2MtMi43NiAwLTUtMi4yNC01LTVzMi4yNC01IDUtNSA1IDIuMjQgNSA1LTIuMjQgNS01IDV6bTAtOGMtMS42NiAwLTMgMS4zNC0zIDNzMS4zNCAzIDMgMyAzLTEuMzQgMy0zLTEuMzQtMy0zLTN6Ii8+PC9zdmc%2B" alt="عرض التوثيق" /></a> <a href="https://github.com/MoAb-01/unifocus/raw/main/docs/UniFocus_Technical_Documentation.pdf"><img src="https://img.shields.io/badge/Download-1E88E5?style=for-the-badge&logo=data:image/svg%2Bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0id2hpdGUiPjxwYXRoIGQ9Ik0xOSA5aC00VjNIOXY2SDVsNyA3IDctN3pNNSAxOHYyaDE0di0ySDV6Ii8+PC9zdmc%2B" alt="تحميل التوثيق" /></a>
</p>

---

## 🤝 المجتمع والدعم

<p align="center">
  <a href="https://github.com/MoAb-01/unifocus/issues/new?template=bug_report.md">
    <img src="https://img.shields.io/badge/Report%20Bug-Open%20Issue-E53935?style=for-the-badge&logo=github&logoColor=white" alt="الإبلاغ عن خطأ" />
  </a>
  &nbsp;
  <a href="https://github.com/MoAb-01/unifocus/issues/new?template=feature_request.md">
    <img src="https://img.shields.io/badge/Suggest%20Feature-New%20Proposal-43A047?style=for-the-badge&logo=github&logoColor=white" alt="اقتراح ميزة" />
  </a>
  &nbsp;
  <a href="https://github.com/MoAb-01/unifocus/discussions">
    <img src="https://img.shields.io/badge/Community-Discussions-0288D1?style=for-the-badge&logo=github&logoColor=white" alt="نقاشات" />
  </a>
  &nbsp;
