# 09 — ACCESSIBILITY MUVOFIQLIGI

**Holat:** Taklif — tasdiqlash kutilmoqda
**Manbalar 2026-12-14 sanasida to'g'ridan-to'g'ri o'qib tekshirildi.**

---

## 1. TEKSHIRILGAN RASMIY MANBALAR

| # | Manba | URL | Holat |
|---|---|---|---|
| 1 | W3C WCAG 2.2 (W3C Recommendation) | https://www.w3.org/TR/WCAG22/ | ✅ O'qildi |
| 2 | Flutter — Accessibility | https://docs.flutter.dev/ui/accessibility | ✅ O'qildi (sahifa yangilangan: 2026-07-31, Flutter 3.50) |
| 3 | Flutter — UI design and styling | https://docs.flutter.dev/ui/accessibility/ui-design-and-styling | ✅ O'qildi |
| 4 | Flutter — Accessibility testing | https://docs.flutter.dev/ui/accessibility/accessibility-testing | ✅ O'qildi |

> ⚠️ **Eslatma:** Flutter manbalari texnologiya tanlovini anglatmaydi.
> Texnologiya bo'yicha qaror **hali qabul qilinmagan** (`11-ochiq-savollar.md`).
> Bu manbalar siz ko'rsatganingiz uchun ishlatildi va ulardagi tavsiyalar
> platformadan qat'i nazar (Android/iOS nativ tavsiyalariga asoslangan) amal qiladi.

---

## 2. WCAG 2.2 MEZONLARI → DIZAYN QARORLARI

Quyidagi qiymatlar WCAG 2.2 matnidan **so'zma-so'z** olingan.

### SC 1.4.3 Contrast (Minimum) — Level AA
> *"The visual presentation of text and images of text has a contrast ratio of at least **4.5:1**"*
> Large Text istisnosi: *"Large-scale text ... have a contrast ratio of at least **3:1**"*

**Dizayndagi ta'siri:**
- Butun rang palitrasi hisoblab chiqildi; har bir matn tokeni uchun nisbat
  `02-design-system.md` da keltirilgan.
- `primary-500` (`#148A66`, 4.32:1) **kichik matn uchun taqiqlandi** — bu
  mezon tufayli. Faqat katta matn / UI elementi uchun ruxsat.
- `ink-400` (`#7C8B82`, 3.58:1) va `gold-600` (`#A8820F`, 3.58:1) — xuddi shu cheklov.
- Asosiy matn `ink-900` (17.85:1) — mezondan ancha yuqori.

### SC 1.4.6 Contrast (Enhanced) — Level AAA
> *"...a contrast ratio of at least **7:1**"*, large text uchun **4.5:1**

**Dizayndagi ta'siri:**
- **Diniy matn uchun AAA maqsad qilib olindi** (T2 "Hurmat" tamoyili):
  - Qur'on sepia rejimi: 14.84:1 ✅
  - Qur'on oq rejimi: 17.85:1 ✅
  - Qur'on tungi rejimi: 14.38:1 ✅
  - Asmaul Husna, duo matni: `ink-900` — 17.85:1 ✅
- Ya'ni diniy matn hech qachon shunchaki AA bilan cheklanmaydi.

### SC 1.4.11 Non-text Contrast — Level AA
> *"The visual presentation of the following have a contrast ratio of at least **3:1** against adjacent color(s): User Interface Components ... Graphical Objects"*

**Dizayndagi ta'siri:**
- **Ikki xil chegara tokeni yaratildi** — aynan shu mezon tufayli:
  - `border-fn` (`#6E7F76`, 4.23:1) — input chegarasi, ya'ni komponentni
    aniqlash uchun **zarur** bo'lgan vizual ma'lumot → 3:1 dan yuqori.
  - `border-dec` (`#E2E8E4`, 1.24:1) — faqat dekorativ ajratuvchi, ma'lumot
    tashimaydi → mezon qo'llanilmaydi.
- Dark theme uchun `d-border-fn` (`#6A887B`, 4.80:1) alohida hisoblandi,
  chunki dastlabki nomzodlar (`#2A3D34` — 1.61:1, `#3A5349` — 2.23:1)
  **mezondan o'tmadi**.
- Kompas strelkasi, progress indikator, checkbox chegarasi — grafik obyekt
  sifatida 3:1 dan yuqori.

### SC 1.4.4 Resize Text — Level AA
> *"text can be resized without assistive technology up to **200 percent** without loss of content or functionality"*

**Dizayndagi ta'siri:**
- Hech qanday matn konteyneri **qat'iy balandlikka ega emas** — balandlik
  mazmundan kelib chiqadi.
- Namoz vaqtlari kartasi, bosh sahifa modul kartalari 200% shriftda
  qayta joylashadi (ikonka + matn gorizontaldan vertikalga o'tadi).
- Bottom navigation yorliqlari 200% da **yashiriladi**, ikonka qoladi va
  teginish maydoni saqlanadi (yorliq screen reader uchun qoladi).
- `08-responsive.md` da 200% holati alohida ko'rsatilgan.

### SC 1.4.12 Text Spacing — Level AA
> Line height ≥ **1.5×** font size; paragraph spacing ≥ **2×**; letter spacing ≥ **0.12×**; word spacing ≥ **0.16×**
> Istisno: *"Human languages and scripts that do not make use of one or more of these text style properties..."*

**Dizayndagi ta'siri:**
- Barcha body matn line-height ≥ 1.5 (body = 1.5, body-lg = 1.6).
- Paragraf orasi 2× (body 16px → 32px = `space-8`).
- **Arabcha matn uchun:** letter-spacing arab yozuvida qo'llanilmaydi
  (harflar bog'lanadi — ulash buziladi), bu yuqoridagi rasmiy istisnoga
  to'g'ri keladi. Arabcha matnga letter-spacing **hech qachon
  qo'llanilmaydi** — bu ham tipografik, ham mezon talabi.

### SC 1.3.4 Orientation — Level AA
> *"Content does not restrict its view and operation to a single display orientation ... unless a specific display orientation is essential"*

**Dizayndagi ta'siri:**
- Barcha 10 modul **portret va landshaft** rejimda ishlaydi.
- Landshaft uchun alohida layout: Qur'on — ikki ustun; namoz vaqtlari —
  yonma-yon; kompas — kompas chapda, ma'lumot o'ngda.
- Hech bir modul orientatsiyani majburlamaydi.

### SC 2.5.8 Target Size (Minimum) — Level AA  *(WCAG 2.2 da yangi)*
> *"The size of the target for pointer inputs is at least **24 by 24 CSS pixels**"*

### SC 2.5.5 Target Size (Enhanced) — Level AAA
> *"The size of the target for pointer inputs is at least **44 by 44 CSS pixels**"*

**Dizayndagi ta'siri:**
- Loyiha **48×48px** minimumni qabul qiladi — bu AA (24px) va AAA (44px)
  talablaridan ham yuqori. Sabab: Flutter/Android tavsiyasi (quyida) va
  foydalanuvchilar orasida keksa avlod ulushi.
- Tasbeh asosiy tugmasi: **≥ 190×190px** (asosiy takroriy harakat).
- Ro'yxat elementi: minimal balandlik 56px.

---

## 3. FLUTTER MANBALARI → DIZAYN QARORLARI

### 3.1 Tappable targets
> Flutter, Accessibility: *"**Tappable targets**. All tappable targets should be at least **48x48 pixels**."*
> Flutter, UI design and styling: *"Both Android and iOS recommend a minimum tap target size of **48x48 dp** and **44x44 pts** respectively. The W3C recommends a minimum target size of 44 by 44 CSS pixels."*

**Ta'siri:** Loyiha minimumi **48×48px** etib belgilandi (yuqoridagi eng qattiq qiymat).
Ikonka tugmalari vizual jihatdan 24px ikonkaga ega bo'lsa ham, teginish
maydoni 48×48px bo'ladi (shaffof padding).

### 3.2 Contrast ratios
> Flutter, Accessibility: *"**Contrast ratios**. We encourage you to have a contrast ratio of at least **4.5:1** between controls or text and the background, with the exception of disabled components."*
> Flutter, UI design and styling (W3C tavsiyasini keltiradi): *"At least **4.5:1** for small text (below 18 point regular or 14 point bold); At least **3.0:1** for large text (18 point and above regular or 14 point and above bold)"*

**Ta'siri:** "Large text" chegarasi aniq belgilandi — **18pt regular / 14pt bold**.
Shuning uchun `primary-500` va `ink-400` faqat `h3` (18px, 600) va undan
kattalarda ishlatiladi. Disabled komponentlar uchun kontrast talab qilinmaydi
(38% opacity ruxsat etiladi).

### 3.3 Scale factors / Large fonts
> Flutter, Accessibility: *"**Scale factors**. The UI should remain legible and usable at very large scale factors for text size and display scaling."*
> Flutter, UI design and styling: *"Flutter text widgets respect this OS setting when determining font sizes ... you should make sure your layout has enough room to render all its contents when the font sizes are increased ... test all parts of your app on a small-screen device configured to use the largest font setting."*

**Ta'siri:** Bu to'g'ridan-to'g'ri test matritsasini belgiladi —
**eng kichik ekran (320px) + eng katta shrift** kombinatsiyasi majburiy
tekshiruv holati sifatida `08-responsive.md` ga kiritildi.

### 3.4 Active interactions / Errors / Context switching
> *"**Active interactions**. Ensure that all active interactions do something."*
> *"**Errors**. Important actions should be able to be undone. In fields that show errors, suggest a correction if possible."*
> *"**Context switching**. Nothing should change the user's context automatically while typing in information."*

**Ta'siri:**
- Har bir tugma uchun natija holati aniqlandi (`05-ekran-holatlari.md`).
- **Xatcho'p o'chirish va zikr hisobini nolga qaytarish — "Bekor qilish"
  (undo) imkoniga ega** (toast ichida 5s).
- Validatsiya **blur'da** ishlaydi, yozayotganda emas (kontekst almashmaydi).

### 3.5 Color vision deficiency
> *"**Color vision deficiency testing**. Controls should be usable and legible in colorblind and grayscale modes."*

**Ta'siri:** Hech qanday holat **faqat rang bilan** ifodalanmaydi:
- Faol namoz: rang + ikonka + weight + chap chekka indikator
- Xato: rang + ikonka + matn
- Bottom nav faol holat: rang + to'ldirilgan ikonka + weight
- Grayscale'da butun interfeys tekshiriladi.

### 3.6 Screen reader
> *"**Screen reader testing**. The screen reader should be able to describe all controls on the page ... Test your app with TalkBack (Android) and VoiceOver (iOS)."*

**Ta'siri:** Har bir ekran uchun semantik yorliqlar talab qilinadi. Maxsus holatlar:
- **Arabcha matn:** `lang` atributi `ar` ga o'rnatiladi, aks holda screen
  reader arabchani noto'g'ri o'qiydi.
- **Qibla kompas:** yo'nalish ovozli e'lon qilinadi ("Qibla 23 daraja o'ngda"),
  chunki vizual strelka ko'rmaydigan foydalanuvchi uchun yaroqsiz.
- **Tasbeh:** har bir bosishda joriy son e'lon qilinadi.
- **Dekorativ naqsh va ramkalar:** screen reader'dan yashiriladi.

### 3.7 Testing (Flutter, Accessibility testing)
> *"We recommend using automated accessibility scanners..."* — Android: **Accessibility Scanner**; iOS: **Xcode > Open Developer Tools > Accessibility Inspector** (`Audit` → `Run Audit`); web: Chrome DevTools "Accessibility" sub-tab.
> Flutter **Accessibility Guideline API**: `androidTapTargetGuideline` (*"minimum size of 48 by 48 pixels"*), `iOSTapTargetGuideline` (*"44 by 44 pixels"*), `labeledTapTargetGuideline`, `textContrastGuideline`.

**Ta'siri:** Dizayn topshirig'iga **tekshiruv ro'yxati** biriktirildi (quyida).
Dizayn shunday tuzildiki, bu avtomatik testlardan o'tsin: 48px teginish
maydoni, barcha interaktiv elementda yorliq, 4.5:1 kontrast.

---

## 3.8 MA'LUM ISTISNO: KALENDAR KATAGI

**Dizaynda 48×48px qoidasidan bitta ongli chetlanish bor.**

| Element | O'lcham | SC 2.5.8 (AA, 24px) | SC 2.5.5 (AAA, 44px) | Flutter (48px) |
|---|---|---|---|---|
| Kalendar oylik grid katagi | ~39px (360px ekranda) | ✅ bajariladi | ❌ | ❌ |
| Boshqa barcha interaktiv element | ≥48px | ✅ | ✅ | ✅ |

**Sabab:** 7 ustunli oylik kalendar 360px kenglikda har bir katakka
~39px dan ortiq joy bera olmaydi (7×48 + oraliqlar = 348px+).

**Kompensatsiya choralari:**
- Kataklar orasida oraliq saqlanadi (SC 2.5.8 "Spacing" istisnosi doirasida)
- Tanlangan kun tafsiloti **alohida katta maydonda** takrorlanadi
- Oy almashtirish tugmalari to'liq 48px
- "Bugunga qaytish" tugmasi to'liq 52px

**Bu chetlanish sizning tasdiqlashingizni talab qiladi.** Muqobil yechim:
haftalik ko'rinish (kattaroq kataklar) — `11-ochiq-savollar.md`.

---

## 4. DIZAYN QABUL QILISH TEKSHIRUV RO'YXATI

Har bir ekran topshirishdan oldin:

- [ ] Barcha matn kontrasti ≥ 4.5:1 (katta matn ≥ 3:1)
- [ ] Diniy matn kontrasti ≥ 7:1 (AAA maqsadi)
- [ ] Barcha interaktiv element ≥ 48×48px (kalendar katagidan tashqari — 3.8-bo'limga qarang)
- [ ] Input/komponent chegarasi ≥ 3:1
- [ ] Hech bir holat faqat rang bilan ifodalanmagan
- [ ] 200% shriftda kontent yo'qolmaydi
- [ ] 320px kenglikda gorizontal scroll yo'q
- [ ] **320px + eng katta shrift** kombinatsiyasi tekshirilgan
- [ ] Portret va landshaft ishlaydi
- [ ] Arabcha matnda `lang="ar"`, letter-spacing yo'q
- [ ] Barcha ikonka tugmasida matnli yorliq (screen reader uchun)
- [ ] `prefers-reduced-motion` holati aniqlangan
- [ ] Grayscale'da tekshirilgan
- [ ] Fokus halqasi barcha interaktiv elementda ko'rinadi
