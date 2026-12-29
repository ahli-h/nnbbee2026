# النشر على استضافة مُدارة

هذا المشروع تطبيق واحد فيه واجهة React/Vite وخادم Express/tRPC يعملان في نفس العملية، ويحتاج قاعدة بيانات MySQL (عبر Drizzle).

الملفات المضافة لتشغيله على استضافة مُدارة:

- `Dockerfile` — بناء الإنتاج: تثبيت الاعتماديات، `pnpm build`، ثم `node dist/index.js` على المنفذ `PORT`.
- `railway.json` — إعداد Railway لاستخدام الـ Dockerfile وفحص الصحة على `/`.
- `.dockerignore` — استبعاد `node_modules` والمخرجات والملفات غير اللازمة من صورة البناء.
- `storage-local/` — نسخة من صور الساعات والشعار داخل المستودع، يقدّمها الخادم على المسار `/manus-storage/*` بدل خدمة التخزين الخارجية.

## خطوات النشر على Railway

1. أنشئ مشروعًا جديدًا واختر **Deploy from GitHub repo** ثم هذا المستودع والفرع المطلوب. سيتعرّف Railway على `Dockerfile` تلقائيًا.
2. من داخل المشروع: **New → Database → MySQL**.
3. في خدمة التطبيق، تبويب **Variables**، أضف:

   | المتغير | القيمة |
   | --- | --- |
   | `DATABASE_URL` | `${{MySQL.MYSQL_URL}}` (مرجع لمتغيرات خدمة MySQL) |
   | `JWT_SECRET` | نص عشوائي طويل (32 حرفًا أو أكثر) |
   | `ADMIN_DASHBOARD_PASSWORD` | كلمة مرور لوحة الإدارة `/admin` |

4. أعد النشر (**Deploy**). عند إقلاع الحاوية تُطبَّق ترحيلات قاعدة البيانات تلقائيًا عبر `pnpm db:migrate`، ثم يبدأ الخادم.
5. من **Settings → Networking → Generate Domain** تحصل على الرابط العام للتطبيق.

## متغيرات اختيارية

| المتغير | الاستخدام |
| --- | --- |
| `OAUTH_SERVER_URL` و `VITE_APP_ID` | تسجيل الدخول عبر OAuth. بدونهما تعمل صفحات العرض والطلب، لكن مسار `/login` لا يكمل المصادقة. `VITE_APP_ID` يُقرأ وقت البناء، لذا يجب إضافته قبل البناء. |
| `BUILT_IN_FORGE_API_URL` و `BUILT_IN_FORGE_API_KEY` | خدمة التخزين الخارجية. غير لازمة ما دام مجلد `storage-local/` يحتوي الصور. |
| `PORT` | منفذ الخادم، الافتراضي `3000`. |

## ملاحظات معروفة

- صورتان لم تكونا متوفرتين في المصدر الأصلي: صورة جهاز الرمز الصلب وصورة دليل الأمان. لذلك تظهران ناقصتين في `/hard-token` و `/security-notice` حتى تُضاف ملفاتهما إلى `storage-local/` بالأسماء:
  `nbe-hard-token-device_9092db02.png` و `nbe-security-notice-guide_6f377b64.png` (وأيضًا النسختان `_5b6ba087` و `_850bf0b0`).
- إعادة رفع الصور إلى WebDev عبر `node scripts/reupload-webdev-assets.mjs` غير مطلوبة عند النشر بهذه الطريقة.

## التشغيل محليًا بنفس صورة الإنتاج

```bash
docker build -t nbe-smartwatch .
docker run --rm -p 3000:3000 -e JWT_SECRET=dev-secret nbe-smartwatch
```

ثم افتح <http://localhost:3000/>. بدون `DATABASE_URL` يبدأ الخادم وتعمل صفحات العرض، لكن الحفظ في قاعدة البيانات لا يعمل.

## بدائل

- **Render**: خدمة Web من نوع Dockerfile تعمل بنفس الصورة، لكن Render لا يوفّر MySQL مُدارًا؛ ستحتاج قاعدة MySQL خارجية (Aiven أو PlanetScale) ووضع رابطها في `DATABASE_URL`.
