# 02 — HIDAYAT DESIGN SYSTEM

**Holat:** Taklif — tasdiqlash kutilmoqda
**Barcha qiymatlar kontrast jihatdan hisoblab tekshirilgan** (WCAG 2.2 bo'yicha, `09-accessibility.md` ga qarang).

---

## 1. COLOR SYSTEM

### 1.1 Asosiy rang — 3 TA VARIANT (tanlovingiz kerak)

| Variant | Nomi | Primary 700 | Xususiyati | Oq matn kontrasti |
|---|---|---|---|---|
| **A** | Zumrad (Emerald) | `#0F6B4F` | Chuqur, sovuqroq, zamonaviy-premium | 6.49:1 ✅ AA |
| **B** | Chuqur Zumrad | `#0B5540` | Eng jiddiy, eng "vazmin" | 8.80:1 ✅ AAA |
| **C** | Klassik Islomiy | `#116B45` | An'anaviy islomiy yashilga yaqinroq | ~6.3:1 ✅ AA |

> **TAVSIYA: Variant A** (`#0F6B4F`) — asosiy sifatida, `#0B5540` (B) esa
> uning 800-pog'onasi sifatida. Bu AAA darajaga chiqish imkonini beradi.
> **Quyidagi butun tizim Variant A asosida yozilgan.** Agar B yoki C ni
> tanlasangiz, butun shkala qayta hisoblanadi.

### 1.2 Primary shkala (Variant A)

| Token | HEX | Qo'llanishi |
|---|---|---|
| `primary-50` | `#E8F5EF` | Eng och fon, tanlangan element foni |
| `primary-100` | `#C7E8D9` | Chip foni, yengil urg'u |
| `primary-200` | `#9BD6BE` | Dekorativ |
| `primary-400` | `#3FB88B` | Dark theme ikkilamchi |
| `primary-500` | `#148A66` | **Faqat katta matn / UI element** (4.32:1) |
| `primary-600` | `#12765A` | Hover holati |
| `primary-700` | `#0F6B4F` | **ASOSIY** — tugma foni, faol holat |
| `primary-800` | `#0B5540` | Sarlavha matni, bosilgan holat (8.80:1 AAA) |
| `primary-900` | `#073B2D` | Eng chuqur urg'u |

> ⚠️ `primary-500` (`#148A66`) kichik matn uchun **ishlatilmaydi** — 4.32:1,
> 4.5:1 dan past. Faqat 18pt+ matn yoki UI chegarasi uchun.

### 1.3 Oltin urg'u (Accent — maksimum 10%)

| Token | HEX | Qo'llanishi | Kontrast (oq fonda) |
|---|---|---|---|
| `gold-600` | `#A8820F` | **Faqat katta matn / ikonka** | 3.58:1 ⚠️ |
| `gold-700` | `#8A6A12` | Matn uchun xavfsiz | 5.06:1 ✅ AA |
| `gold-500` | `#C9A227` | Dekorativ chiziq, ramka |
| `gold-light` | `#E3B94A` | Dark theme (10.01:1 ✅ AAA) |

### 1.4 Neytral (Ink) shkala — Light theme

| Token | HEX | Qo'llanishi | Kontrast |
|---|---|---|---|
| `ink-900` | `#0E1A14` | Asosiy matn | 17.85:1 ✅ AAA |
| `ink-700` | `#2C3B33` | Kuchli ikkilamchi matn | 11.79:1 ✅ AAA |
| `ink-500` | `#5B6B62` | Ikkilamchi matn | 5.64:1 ✅ AA |
| `ink-400` | `#7C8B82` | **Faqat katta matn** | 3.58:1 ⚠️ |
| `border-fn` | `#6E7F76` | **Funksional chegara** (input) | 4.23:1 ✅ |
| `border-dec` | `#E2E8E4` | Dekorativ ajratuvchi (1.24:1 — ruxsat etilgan, chunki ma'lumot tashimaydi) |
| `surface` | `#FFFFFF` | Asosiy yuza |
| `surface-alt` | `#F7F9F7` | Ekran foni |
| `surface-sunken` | `#EFF3F0` | Chuqurlashtirilgan maydon |

### 1.5 Dark theme

| Token | HEX | Kontrast |
|---|---|---|
| `d-surface` | `#0B1511` | — |
| `d-surface-elev` | `#15241D` | — |
| `d-ink-900` | `#E8F0EB` | 16.02:1 ✅ AAA |
| `d-ink-500` | `#A9BDB2` | 9.39:1 ✅ AAA |
| `d-ink-400` | `#7F948A` | 5.76:1 ✅ AA |
| `d-primary` | `#4FC79A` | 8.82:1 ✅ AAA |
| `d-on-primary` | `#06120D` | 9.06:1 ✅ AAA (yashil tugma ustida) |
| `d-border-fn` | `#6A887B` | 4.80:1 ✅ |
| `d-focus` | `#7FE3B8` | 12.02:1 ✅ AAA |

### 1.6 Semantik ranglar

| Holat | Light | Kontrast | Dark | Kontrast |
|---|---|---|---|---|
| Success | `#0F7A4F` | 5.36:1 ✅ | `#5BD39C` | 9.95:1 ✅ |
| Warning | `#8A5A00` | 5.93:1 ✅ | `#F5C04E` | 11.09:1 ✅ |
| Error | `#A01B14` | 7.89:1 ✅ AAA | `#FF8A80` | 8.14:1 ✅ AAA |
| Info | `#0F6B4F` | 6.49:1 ✅ | `#4FC79A` | 8.82:1 ✅ |

### 1.7 Qur'on o'qish yuzasi (maxsus)

O'qish uchun uchta rejim:

| Rejim | Fon | Matn | Kontrast |
|---|---|---|---|
| Oq | `#FFFFFF` | `#0E1A14` | 17.85:1 ✅ |
| **Sepia** (tavsiya, standart) | `#F6F1E4` | `#10211A` | 14.84:1 ✅ |
| Tungi | `#0B1511` | `#E9E2CF` | 14.38:1 ✅ |

Oyat raqami (sepia fonda): `#7A5E10` — 5.42:1 ✅ AA

### 1.8 Rang taqsimoti qoidasi (60-30-10)
- **60%** neytral yuza (`surface`, `surface-alt`)
- **30%** primary (sarlavha, tugma, faol holat, 3D ikonka asosi)
- **10%** gold accent — **bundan oshmasligi shart**

---

## 2. TYPOGRAPHY SYSTEM (lotin / kirill)

### 2.1 Shrift tanlovi — variantlar (tasdiq kerak)

| Variant | Shrift | Sabab | Litsenziya |
|---|---|---|---|
| **A (tavsiya)** | **Inter** | O'zbek lotin + kirill to'liq qoplaydi, ekran uchun optimal, raqamlar aniq | SIL OFL |
| B | Manrope | Yumaloqroq, "premium" his | SIL OFL |
| C | Plus Jakarta Sans | Zamonaviy, yuqori shaxsiyat | SIL OFL |

> Barcha variantlar **bepul va ochiq litsenziyali** — tijoriy loyihada muammosiz.
> O'zbek tilidagi `oʻ`, `gʻ`, `ʼ` belgilari Inter'da to'liq qo'llab-quvvatlanadi.

### 2.2 Tipografik shkala

Asos: 16px (body). Nisbat: ~1.2 (Minor Third'ga yaqin, ekran uchun vazmin).

| Token | Size | Line-height | Weight | Letter-spacing | Qo'llanishi |
|---|---|---|---|---|---|
| `display` | 40px | 1.15 (46px) | 700 | -0.02em | Namoz vaqti katta raqami |
| `h1` | 28px | 1.25 (35px) | 700 | -0.01em | Ekran sarlavhasi |
| `h2` | 22px | 1.3 (29px) | 600 | -0.01em | Bo'lim sarlavhasi |
| `h3` | 18px | 1.35 (24px) | 600 | 0 | Karta sarlavhasi |
| `body-lg` | 17px | 1.6 (27px) | 400 | 0 | Uzun o'qish matni (duo, ta'lim) |
| `body` | 16px | 1.5 (24px) | 400 | 0 | Standart matn |
| `body-sm` | 14px | 1.5 (21px) | 400 | 0 | Ikkilamchi ma'lumot |
| `caption` | 13px | 1.4 (18px) | 500 | 0.01em | Yorliq, meta |
| `overline` | 12px | 1.3 (16px) | 600 | 0.08em | Bo'lim yorlig'i (CAPS) |

### 2.3 Qat'iy tipografika qoidalari
1. **Maksimum 3 ta weight** bir ekranda (400 / 600 / 700). 300 va 800 ishlatilmaydi.
2. **12px dan kichik matn yo'q** — hech qanday holatda.
3. Uzun matn (duo, ta'lim) uchun **body-lg (17px)** — 16px emas.
4. Bitta ekranda **4 tadan ortiq o'lcham** ishlatilmaydi.
5. Matn bloki kengligi **maksimum ~70 belgi**.

---

## 3. ARABIC TYPOGRAPHY — qisqacha
To'liq spetsifikatsiya: `06-arabcha-tipografiya.md`

| Token | Size | Line-height | Qo'llanishi |
|---|---|---|---|
| `ar-ayah` | 30px | **2.1 (63px)** | Qur'on oyati |
| `ar-ayah-lg` | 34px | 2.1 | Katta rejim |
| `ar-dua` | 26px | 2.0 | Duo matni |
| `ar-name` | 38px | 1.8 | Asmaul Husna ismi |
| `ar-inline` | 22px | 1.9 | Matn ichidagi arabcha |

> Arabcha line-height **hech qachon 1.8 dan past bo'lmaydi** — harakat
> (tashkil) belgilari yuqori/pastga chiqadi va kesiladi.

---

## 4. SPACING SYSTEM

**8pt asosli ritm**, 4pt yarim qadam bilan.

| Token | px | Qo'llanishi |
|---|---|---|
| `space-1` | 4 | Ikonka↔matn ichki oraliq |
| `space-2` | 8 | Element ichidagi zich oraliq |
| `space-3` | 12 | Matn qatorlari orasi |
| `space-4` | 16 | **Standart padding** (karta ichi, ekran chekkasi) |
| `space-5` | 20 | Kartalar orasi |
| `space-6` | 24 | Bo'limlar orasi |
| `space-8` | 32 | Katta bo'lim ajratish |
| `space-10` | 40 | Ekran yuqori bo'sh joyi |
| `space-12` | 48 | Maxsus katta oraliq |

**Ekran chekka padding:** 16px (kichik ekran) → 20px (standart) → 24px (katta).

---

## 5. GRID SYSTEM

| Ekran kengligi | Ustun | Gutter | Margin |
|---|---|---|---|
| 320–359px (kichik) | 4 | 12px | 16px |
| 360–599px (standart telefon) | 4 | 16px | 20px |
| 600–904px (katta / planshet) | 8 | 20px | 24px |
| 905px+ (planshet landscape) | 12 | 24px | 32px (markazlashgan, max 840px kontent) |

---

## 6. BORDER RADIUS

| Token | px | Qo'llanishi |
|---|---|---|
| `radius-xs` | 6 | Kichik chip, badge |
| `radius-sm` | 10 | Input, kichik tugma |
| `radius-md` | 14 | **Standart tugma** |
| `radius-lg` | 20 | **Standart karta** |
| `radius-xl` | 28 | Katta karta, bottom sheet yuqorisi |
| `radius-full` | 999 | Doira (tasbeh tugmasi, avatar) |

**Qoida:** ichma-ich joylashgan elementlarda tashqi radius ichkisidan
*kamida 4px katta* bo'ladi (optik to'g'rilik).

---

## 7. ELEVATION VA SHADOW

Premium chuqurlik = **ikki qatlamli yumshoq soya**, qattiq qora soya emas.
Soya rangi — neytral qora emas, **yashil tonli** (`#0B2E22`).

| Level | Qo'llanishi | Light theme | Dark theme |
|---|---|---|---|
| `e0` | Tekis yuza | yo'q | yo'q |
| `e1` | Karta | `0 1px 2px rgba(11,46,34,.06), 0 2px 8px rgba(11,46,34,.04)` | chegara bilan almashtiriladi |
| `e2` | Ko'tarilgan karta | `0 2px 4px rgba(11,46,34,.07), 0 8px 20px rgba(11,46,34,.06)` | `+1px border #243830` |
| `e3` | Bottom nav / app bar | `0 -2px 12px rgba(11,46,34,.05)` | `1px border-top` |
| `e4` | Bottom sheet / dialog | `0 8px 16px rgba(11,46,34,.10), 0 24px 48px rgba(11,46,34,.10)` | `+border` |

> **Dark theme'da soya o'rniga chegara ishlatiladi** — qorong'i fonda soya
> ko'rinmaydi. Bu qoida qat'iy.

---

## 8. 3D ICON STYLE — qisqacha
To'liq: `07-3d-ikonka-tizimi.md`

- **Format: SVG** (vektor) — `prototype/icons.svg`, 10 ta ikonka tayyor
- **Har bir modul o'z rangida** — ro'yxatda darhol farqlanadi
- Canvas: 64×64, plitka 60×60, radius 17
- Interfeysda: 96px (empty state), 56px (karta), 40px, 28px (nav), 24px (ro'yxat)
- Yorug'lik: yuqori-chap **135°, yagona manba** — barcha ikonkada bir xil
- Detal palitrasi (krem/oltin/oq) **barcha ikonkada bir xil** — tizimni shu ushlab turadi
- Material: yarim-mat, metall yaltirashsiz

---

## 9. KOMPONENTLAR

### 9.1 Buttons

| Variant | Fon | Matn | Balandlik | Qo'llanishi |
|---|---|---|---|---|
| **Primary** | `primary-700` | `#FFFFFF` | 52px | Asosiy harakat (ekranda 1 ta) |
| **Secondary** | `primary-50` | `primary-800` | 52px | Ikkilamchi harakat |
| **Outline** | shaffof + `border-fn` 1.5px | `primary-800` | 52px | Uchlamchi |
| **Ghost** | shaffof | `primary-800` | 48px | Ro'yxat ichidagi harakat |
| **Destructive** | `error` | `#FFFFFF` | 52px | O'chirish (tasdiq bilan) |
| **Icon button** | shaffof | — | **48×48px** | Faqat ikonka (tooltip shart) |

**Holatlar (har bir variant uchun):** default / hover / pressed / focused / disabled / loading

- Pressed: `scale(0.98)` + rang bir pog'ona chuqurroq
- Focused: **2px tashqi halqa** + 2px offset (`focus` rangi)
- Disabled: 38% opacity (disabled uchun kontrast talabi yo'q — SC 1.4.3 istisnosi)
- Loading: matn o'rnida spinner, kenglik o'zgarmaydi (layout shift yo'q)

**Minimal teginish maydoni: 48×48px** — barcha interaktiv elementlar uchun
(Flutter tavsiyasi; WCAG 2.5.8 minimumi 24×24 dan yuqori).

### 9.2 Cards

| Variant | Tuzilishi |
|---|---|
| `card-module` | 3D ikonka (56px) + sarlavha + tavsif. Bosh sahifa uchun |
| `card-prayer` | Namoz nomi + arabcha nomi + vaqt. Faol holat alohida |
| `card-content` | Sarlavha + meta + chevron. Ro'yxat uchun |
| `card-stat` | Katta raqam + yorliq. Zikr statistikasi |
| `card-hero` | Keyingi namoz — eng katta, gradient yuza |

Standart: `radius-lg` (20px), `space-4` (16px) padding, `e1` elevation.

### 9.3 Navigation

**Bottom Navigation** — 5 ta element (maksimum):
`Bosh sahifa` · `Namoz` · `Qur'on` · `Duolar` · `Ko'proq`

- Balandlik: 64px + safe-area inset
- Faol holat: 3D ikonka to'liq rangli + yorliq `primary-800` + 600 weight
- Nofaol: ikonka monoxrom + yorliq `ink-500` + 400 weight
- **Faol holat faqat rang bilan emas** — ikonka to'lishi + weight bilan ham
  farqlanadi (SC 1.4.1 Use of Color)

**App Bar** — balandlik 56px, sarlavha chapda (h2), harakat o'ngda.
Qur'on o'qishda: scroll'da yashirinadi (immersive).

### 9.4 Dialogs
- Kenglik: ekran − 48px, maksimum 340px
- `radius-xl` (28px), `e4`
- Tuzilishi: sarlavha (h3) → matn (body) → harakatlar (o'ngda, 2 tadan ko'p emas)
- **Destruktiv dialog:** harakat nomi aniq ("Xatcho'pni o'chirish", "OK" emas)

### 9.5 Bottom Sheets
- Yuqori radius: `radius-xl` (28px)
- Drag handle: 36×4px, `ink-400`, markazda
- Maksimum balandlik: ekranning 85%
- Qo'llanishi: sura tanlash, sozlamalar, ulashish, filtr

### 9.6 Input components
- Balandlik: 52px
- Chegara: 1.5px `border-fn` (4.23:1 — SC 1.4.11 ✅)
- Focused: 2px `primary-700`
- Error: 2px `error` + **ikonka + matn** (faqat rang emas)
- **Yorliq har doim ko'rinadi** (floating label yoki tepada) —
  placeholder yorliq o'rnini bosmaydi
- Validatsiya: blur'da, yozayotganda emas

### 9.7 Loading va status komponentlari

| Davomiylik | Yechim |
|---|---|
| < 100ms | Indikator **yo'q** |
| 100ms – 1s | Inline spinner (16px) |
| > 1s | **Skeleton** — kontent shaklini takrorlaydi |
| Noma'lum | Skeleton + 10s dan keyin "Hali ham yuklanmoqda" matni |

- Skeleton: `surface-sunken` fon, 1.5s shimmer (reduced-motion'da statik)
- Toast: pastda, 48px dan yuqorida, 4s, swipe bilan yopiladi
- Progress: aniq qiymat bo'lsa — determinate; aks holda indeterminate

---

## 10. MOTION
To'liq: `08-responsive.md` va quyida

| Token | Davomiylik | Easing | Qo'llanishi |
|---|---|---|---|
| `motion-instant` | 100ms | ease-out | Holat o'zgarishi (tugma bosish) |
| `motion-fast` | 180ms | `cubic-bezier(.2,0,0,1)` | Kichik element kirishi |
| `motion-base` | 240ms | `cubic-bezier(.2,0,0,1)` | Ekran o'tishi, sheet |
| `motion-slow` | 320ms | `cubic-bezier(.2,0,0,1)` | Katta sheet, dialog |

**Faqat `transform` va `opacity` animatsiya qilinadi** (layout/paint emas).

**`prefers-reduced-motion: reduce` holatida:**
- Barcha harakat → faqat opacity (120ms) yoki bir zumda
- Tasbeh animatsiyasi → statik raqam o'zgarishi
- Skeleton shimmer → statik
- Kompas strelkasi → **harakat saqlanadi** (bu funksional ma'lumot, bezak emas)
