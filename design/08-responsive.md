# 08 — RESPONSIVE DIZAYN (ekran o'lchamlariga moslashuv)

**Holat:** Taklif — tasdiqlash kutilmoqda

---

## 1. BREAKPOINT TIZIMI

| Nomi | Kenglik | Qurilma misoli | Ustun |
|---|---|---|---|
| **XS** | 320–359px | Eski/kichik telefonlar | 4 |
| **SM** | 360–413px | **Standart Android** (eng keng tarqalgan) | 4 |
| **MD** | 414–599px | Katta telefonlar (Pro/Max) | 4 |
| **LG** | 600–904px | Kichik planshet, telefon landshaft | 8 |
| **XL** | 905px+ | Planshet landshaft | 12 (max 840px kontent) |

**Asosiy maqsad: SM (360px).** Dizayn shu kenglikda mукаммal bo'lishi kerak.
**Eng qiyin holat: XS (320px) + eng katta shrift.**

---

## 2. MODULLAR BO'YICHA MOSLASHUV

### 01 — Bosh sahifa

| Breakpoint | O'zgarish |
|---|---|
| XS (320) | Modul gridi **2 ustun** qoladi, ikonka 40px ga kichrayadi, padding 16px |
| SM/MD | Standart: 2 ustun grid, 56px ikonka, padding 20px |
| LG | Modul gridi **3 ustun**; hero karta va namoz vaqtlari **yonma-yon** |
| XL | Kontent markazda, maksimum 840px; grid 4 ustun |

### 02 — Namoz vaqtlari

| Breakpoint | O'zgarish |
|---|---|
| XS | Arabcha nom **yashiriladi** (joy yetmasa), faqat o'zbekcha nom + vaqt |
| SM/MD | To'liq: o'zbekcha + arabcha + vaqt |
| LG (landshaft) | Ikki ustun: 3 ta namoz chapda, 3 ta o'ngda |
| XL | Markazlashgan, keyingi namoz katta karta sifatida yonida |

### 03 — Qibla kompas

| Breakpoint | O'zgarish |
|---|---|
| XS | Kompas diametri ekran kengligining 80% |
| SM/MD | Kompas 85%, raqamli ma'lumot ostida |
| **LG (landshaft)** | **Kompas chapda, raqamli ma'lumot o'ngda** (vertikal joy kam) |
| XL | Kompas markazda, maksimum 400px diametr |

### 04 — Zikr tasbeh

| Breakpoint | O'zgarish |
|---|---|
| XS | Asosiy tugma 170px (minimum), hisoblagich 52px |
| SM/MD | Tugma 190px, hisoblagich 60px |
| LG (landshaft) | **Hisoblagich chapda, tugma o'ngda** (bosh barmoq uchun qulay) |
| XL | Markazda, tugma 240px |

### 05 — Kalendar

| Breakpoint | O'zgarish |
|---|---|
| XS (320) | Katak ~35px, milodiy kun **kichikroq** |
| SM/MD (360–414) | Katak ~39–45px, ikkala sana ko'rinadi |
| LG | Katak kattaroq, tanlangan kun tafsiloti **yonida** |
| XL | Kalendar chapda, tafsilot o'ngda (ikki panel) |

### 06 — Asmaul Husna

| Breakpoint | O'zgarish |
|---|---|
| XS–MD | 1 ustunli ro'yxat |
| LG | **2 ustunli** ro'yxat |
| XL | Ro'yxat chapda, tanlangan ism o'ngda (master-detail) |

### 07 — Qur'on (eng muhim)

| Breakpoint | O'zgarish |
|---|---|
| XS | Arabcha shrift standart 26px, padding 16px |
| SM/MD | Arabcha 30px, padding 20px |
| **LG (landshaft)** | **Ikki ustunli o'qish** (kitob kabi) — ixtiyoriy, sozlamada |
| XL | Kontent maksimum 680px kenglikda **markazlashadi** (o'qish qulayligi) |

> **Muhim:** Arabcha matn kengligi hech qachon 680px dan oshmaydi —
> juda uzun qator o'qishni qiyinlashtiradi.

### 08 — Duolar

| Breakpoint | O'zgarish |
|---|---|
| XS | Kategoriya gridi 2 ustun, ikonka kichikroq |
| SM/MD | 2 ustun standart |
| LG | 3 ustun |
| XL | Kategoriya chapda, duo o'ngda (master-detail) |

### 09 / 10 — Ta'lim modullari

| Breakpoint | O'zgarish |
|---|---|
| XS | Vizual sxema balandligi kamayadi (40% → 30%) |
| SM/MD | Standart |
| **LG (landshaft)** | **Sxema chapda, matn o'ngda** |
| XL | Markazda, maksimum 720px |

---

## 3. KATTA SHRIFT (200%) HOLATI

WCAG SC 1.4.4 va Flutter "Scale factors" tavsiyasiga ko'ra.

### Umumiy qoidalar
1. **Hech bir matn konteyneri qat'iy balandlikka ega emas**
2. Gorizontal joylashuv → vertikal joylashuvga o'tadi
3. Matn **hech qachon kesilmaydi** (`overflow: hidden` + ellipsis
   faqat sura nomi kabi takrorlanuvchi elementlarda)

### Komponent bo'yicha

| Komponent | 100% | 200% |
|---|---|---|
| Bottom nav | Ikonka + yorliq | **Faqat ikonka** (yorliq screen reader'da qoladi), balandlik 64px |
| Modul kartasi | Ikonka chapda, matn o'ngda | **Ikonka tepada, matn ostida** (vertikal) |
| Namoz qatori | Nom + arabcha + vaqt (gorizontal) | Nom tepada, vaqt ostida (vertikal), arabcha yashiriladi |
| Hero karta | Gorizontal joylashuv | Vertikal, balandlik oshadi |
| Tugma | Bitta qator | Ikki qatorgacha, balandlik oshadi (min 52px) |
| Kalendar katak | Ikki sana | **Faqat hijriy kun**, milodiy tanlanganda ko'rinadi |

> ⚠️ **Kalendar katagi 48px qoidasidan istisno:** 7 ustunli grid 360px ekranda
> katakni ~39px ga cheklaydi. SC 2.5.8 (AA, 24px) bajariladi; SC 2.5.5 (AAA, 44px)
> va Flutter 48px tavsiyasi bajarilmaydi. Hujjatlashtirilgan murosa —
> `03-ux-tuzilma.md` 05-modul bo'limiga qarang.

### ⚠️ Majburiy test holati
> **320px kenglik + eng katta tizim shrifti** — bu kombinatsiya
> har bir ekran uchun tekshirilishi **shart** (Flutter hujjati aynan
> shuni tavsiya qiladi: *"test all parts of your app on a small-screen
> device configured to use the largest font setting"*).

---

## 4. ORIENTATSIYA (SC 1.3.4)

**Barcha 10 modul portret va landshaft rejimda ishlaydi.**
Hech bir modul orientatsiyani majburlamaydi.

| Modul | Landshaftdagi asosiy o'zgarish |
|---|---|
| 01 Bosh sahifa | Hero + vaqtlar yonma-yon |
| 02 Namoz vaqtlari | Ikki ustun (3+3) |
| 03 Qibla | Kompas chapda, ma'lumot o'ngda |
| 04 Zikr | Hisoblagich chapda, tugma o'ngda |
| 05 Kalendar | Grid chapda, tafsilot o'ngda |
| 06 Asmaul Husna | Ikki ustunli ro'yxat |
| 07 Qur'on | Ikki ustunli o'qish (ixtiyoriy) |
| 08 Duolar | Master-detail |
| 09/10 Ta'lim | Sxema chapda, matn o'ngda |

---

## 5. XAVFSIZ ZONALAR (safe areas)

| Zona | Qoida |
|---|---|
| Yuqori (notch / status bar) | App bar inset'ni hisobga oladi |
| Past (gesture bar) | Bottom nav + inset; asosiy tugmalar inset ustida |
| Chekka (curved display) | Minimum 16px gorizontal padding |
| Qur'on o'qish | Matn hech qachon notch/gesture zonasiga kirmaydi |

---

## 6. BOSH BARMOQ ZONASI (thumb zone)

Telefonni bir qo'lda ushlaganda qulay zona — ekranning **pastki 60%**.

| Element | Joylashuvi | Sabab |
|---|---|---|
| Zikr asosiy tugmasi | **Pastki yarim** | Eng ko'p takrorlanadigan harakat |
| Bottom navigation | Pastda | Standart |
| Qur'on sura tanlash | Pastki panel | O'qish paytida tez-tez ishlatiladi |
| Asosiy CTA tugmalar | Pastda | Qulay yetish |
| Destruktiv harakatlar | **Yuqorida yoki dialogда** | Tasodifan bosilmasligi uchun |
