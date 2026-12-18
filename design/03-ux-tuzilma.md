# 03 — 10 MODULNING UX TUZILMASI VA EKRANLAR XARITASI

**Holat:** Taklif — tasdiqlash kutilmoqda
**Qoida:** Faqat tasdiqlangan funksiyalar. Yangi funksiya qo'shilmadi.

---

## UMUMIY NAVIGATSIYA MODELI

**Bottom Navigation (5 ta):**
`Bosh sahifa` · `Namoz` · `Qur'on` · `Duolar` · `Ko'proq`

10 modul 5 ta tabga quyidagicha taqsimlandi:

| Tab | Modullar |
|---|---|
| Bosh sahifa | 01 (barcha modullarga kirish nuqtasi) |
| Namoz | 02 Namoz vaqtlari + 03 Qibla (yuqori tab) |
| Qur'on | 07 Qur'on |
| Duolar | 08 Duolar |
| Ko'proq | 04 Zikr, 05 Kalendar, 06 Asmaul Husna, 09 Namoz o'rgatish, 10 Tahorat |

> **Sabab:** 10 modulni 10 ta tabga joylash mumkin emas (maksimum 5).
> Eng ko'p ishlatiladigan 4 modul alohida tabda; qolganlari "Ko'proq"da
> **va** bosh sahifada to'g'ridan-to'g'ri kirish bilan.
> **Bu taqsimot tasdiqlashingizni talab qiladi** — `11-ochiq-savollar.md`.

---

# 01. BOSH SAHIFA

### Foydalanuvchi qanday kiradi
Ilova ochilishida — standart ekran.

### Ekran tuzilishi (yuqoridan pastga)
1. **Salomlashuv zonasi** (`space-6` padding)
   - Hijriy sana (katta) + milodiy sana (kichik)
   - Joylashuv nomi + o'zgartirish tugmasi
2. **HERO: Keyingi namoz kartasi** — ekrandagi eng muhim element
   - Namoz nomi (h1) + arabcha nomi
   - **Qolgan vaqt (display, 40px)** — eng katta element
   - Aniq vaqt (body)
   - Progress indikatori (oldingi namozdan keyingisiga)
3. **Bugungi namoz vaqtlari** — gorizontal 6 ta kichik ustun
   (Bomdod · Quyosh · Peshin · Asr · Shom · Xufton)
   - Faol namoz ajratilgan: rang + weight + ustki indikator
4. **Tezkor harakatlar** — 2 ta katta karta: `Qibla` · `Zikr`
5. **Modullar gridi** — 2 ustunli, 3D ikonka + nom
   (Qur'on · Duolar · Asmaul Husna · Kalendar · Namoz o'rgatish · Tahorat)
6. **Davom ettirish kartasi** (shartli) — "Oxirgi o'qilgan: …"
   *faqat Qur'on o'qilgan bo'lsa ko'rinadi*

### Vizual iyerarxiya
1-darajali: qolgan vaqt raqami → 2: namoz nomi → 3: bugungi vaqtlar →
4: modul kartalari → 5: sana/joylashuv

### Foydalanuvchi amallari
- Hero kartani bosish → Namoz vaqtlari moduli
- Modul kartasini bosish → tegishli modul
- Joylashuvni bosish → joylashuv tanlash (bottom sheet)
- Pastga tortish (pull-to-refresh) → namoz vaqtlarini yangilash

### Ekranlar xaritasi
```
Bosh sahifa
├── Joylashuv tanlash (bottom sheet)
├── → 02 Namoz vaqtlari
├── → 03 Qibla
├── → 04 Zikr
├── → 05 Kalendar
├── → 06 Asmaul Husna
├── → 07 Qur'on (yoki oxirgi o'qilgan joyga)
├── → 08 Duolar
├── → 09 Namoz o'rgatish
└── → 10 Tahorat o'rgatish
```

---

# 02. NAMOZ VAQTLARI

### Foydalanuvchi qanday kiradi
Bottom nav "Namoz" tabi, yoki bosh sahifadagi hero karta.

### Ekran tuzilishi
1. **App bar:** "Namoz vaqtlari" + sozlamalar ikonkasi
2. **Sana navigatori:** ‹ Bugun › (chap/o'ng bilan kun almashtirish)
   - Hijriy + milodiy sana
3. **Keyingi namoz banneri** — qolgan vaqt
4. **6 ta namoz qatori** (asosiy kontent):
   ```
   ┌──────────────────────────────────────┐
   │ ▎[ikonka] Bomdod    الفجر     05:42  │  ← faol: chap indikator
   │   [ikonka] Quyosh   الشروق    07:04  │
   │   [ikonka] Peshin   الظهر     12:18  │
   └──────────────────────────────────────┘
   ```
   - Har bir qator: 64px balandlik (48px minimumdan yuqori)
   - Faol namoz: `primary-50` fon + chap 4px indikator + 600 weight
   - O'tgan namozlar: `ink-500` (lekin ≥4.5:1)
5. **Qo'shimcha ma'lumot** (ixcham): hisoblash usuli, joylashuv

### Tab tuzilishi (yuqorida)
`Vaqtlar` | `Qibla` — 02 va 03 modullar bir tabda birlashtirilgan

### Foydalanuvchi amallari
- Kun almashtirish (‹ ›)
- Namoz qatorini bosish → eslatma sozlamasi (bottom sheet)
- Sozlamalar → hisoblash usuli, joylashuv

> ⚠️ **Eslatma (notification) funksiyasi:** topshiriqda aniq ko'rsatilmagan.
> Dizaynда interfeys joyi qoldirildi, lekin **funksiya sifatida tasdiqlanmagan**
> deb belgilandi. — `11-ochiq-savollar.md`

### Holatlar
- **Loading:** skeleton — 6 ta qator shakli
- **Empty:** joylashuv aniqlanmagan → "Joylashuvni tanlang" + tugma
- **Error:** joylashuv xatosi → oxirgi keshlangan vaqtlar + ogohlantirish banneri
- **Offline:** keshlangan vaqtlar + "Oxirgi yangilanish: …" yozuvi

---

# 03. QIBLA KOMPAS

### Foydalanuvchi qanday kiradi
"Namoz" tabidagi `Qibla` tab, yoki bosh sahifadagi tezkor harakat.

### Ekran tuzilishi
1. **App bar:** "Qibla"
2. **Aniqlik banneri** (yuqorida, muhim):
   - Yashil: "Aniqlik yaxshi"
   - Sariq: "Telefonni 8 shaklida harakatlantiring" (kalibrovka)
   - Qizil: "Kompas mavjud emas" / "Magnit xalaqit"
3. **Kompas (markaziy element)** — ekranning ~55%
   - Tashqi halqa: daraja belgilari (0/90/180/270)
   - Ichki: qibla strelkasi (3D, oltin uchi)
   - Markazda: Ka'ba yo'nalishi belgisi
   - **To'g'rilanganda:** halqa yashil bo'ladi + **haptik javob** + ikonka
4. **Raqamli ma'lumot:**
   - Qibla burchagi: `243°`
   - Masofa: `4 127 km`
   - Joriy yo'nalish: `218°`
5. **Yordam havolasi:** "Kompas qanday ishlaydi?"

### Vizual iyerarxiya
Kompas strelkasi → aniqlik holati → raqamli burchak → masofa

> **T3 "Aniqlik" tamoyili:** kompas aniqligi **har doim ochiq ko'rsatiladi.**
> Noto'g'ri yo'nalishni "ishonchli" qilib ko'rsatish — dizayn xatosi.

### Accessibility (maxsus)
- Yo'nalish **ovozli e'lon qilinadi**: "Qibla 23 daraja o'ngda"
- To'g'rilanganda haptik + ovozli tasdiq (faqat vizualga tayanmaydi)

### Holatlar
- **Loading:** kompas konturi + "Kalibrovka qilinmoqda"
- **Error (sensor yo'q):** kompas o'rniga — faqat burchak raqami + xarita
  yo'nalishi tushuntirishi
- **Error (xalaqit):** qizil banner + kalibrovka ko'rsatmasi

---

# 04. ZIKR TASBEH

### Foydalanuvchi qanday kiradi
Bosh sahifa tezkor harakat, yoki "Ko'proq" tab.

### Ekran tuzilishi
1. **App bar:** "Zikr" + tarix/sozlama ikonkasi
2. **Joriy zikr tanlovi** (yuqorida, ixcham chip)
   - Tanlangan zikr nomi + nishon soni (33 / 99 / cheksiz)
3. **Hisoblagich (markaziy)** — eng katta element
   - **Joriy son** (display, 64px+) — ekranning markazida
   - Dumaloq progress halqasi (nishonga nisbatan)
   - Aylana atrofida tasbeh donalari ko'rsatkichi
4. **ASOSIY TUGMA** — **≥190×190px dumaloq**
   - Ekranning pastki yarmida (bosh barmoq zonasi)
   - Bosilganda: `scale(0.97)` + haptik + son o'zgaradi
5. **Boshqaruv:** `Qayta boshlash` (tasdiq bilan) · `Zikrni almashtirish`
6. **Statistika kartasi:** bugungi umumiy son

### Foydalanuvchi amallari
- Katta tugmani bosish → +1
- Nishonga yetganda → haptik + vizual tasdiq (sonni avtomatik nolga qaytarmaydi)
- Qayta boshlash → **tasdiq dialogi** + "Bekor qilish" (undo) imkoniyati

### Vizual iyerarxiya
Joriy son → asosiy tugma → progress halqasi → zikr nomi → statistika

### Holatlar
- **Empty:** hisob 0 — "Boshlash uchun bosing"
- **Success:** nishonga yetdi — halqa to'ladi + tasdiq
- **Error:** amaliy ravishda yo'q (offline ishlaydi)

> ⚠️ **Zikr matnlari** — qaysi zikrlar ro'yxati bo'lishi **tasdiqlanmagan**.
> Dizaynda struktura tayyor, mazmun joy egallovchi. — `10-MANBALAR`

---

# 05. ISLOMIY KALENDAR

### Foydalanuvchi qanday kiradi
"Ko'proq" tab, yoki bosh sahifadagi sana zonasini bosish.

### Ekran tuzilishi
1. **App bar:** oy nomi (hijriy) + yil · ‹ › navigatsiya
2. **Ikki sana sarlavhasi** — hijriy va milodiy **teng hurmatda**
   - Hijriy: katta (h1), Milodiy: ostida (body)
3. **Oy gridi** (7 ustun × 5-6 qator)
   - Har bir katak: hijriy kun (katta) + milodiy kun (kichik, pastda)
   - **Bugun:** to'ldirilgan doira + 600 weight
   - Tanlangan kun: chegara halqasi
   - Katak o'lchami: **~39–42px** (360px ekranda) — pastdagi istisnoga qarang
4. **Tanlangan kun tafsiloti** (grid ostida):
   - To'liq hijriy sana + milodiy sana
   - Hafta kuni
5. **Oy almashtirish:** gorizontal swipe + ‹ › tugmalari

> ⚠️ **Hisoblangan istisno — kalendar katagi:**
> 7 ustunli oylik gridda 360px ekranda har bir katak **~39px** bo'ladi
> (7×48px + oraliqlar = 348px+ — ekranga sig'maydi).
> - WCAG **SC 2.5.8 (AA, 24×24px)** — ✅ bajariladi (39 > 24)
> - WCAG **SC 2.5.5 (AAA, 44×44px)** va Flutter 48px tavsiyasi — ❌ bajarilmaydi
>
> Bu **ongli va hujjatlashtirilgan murosa**: oylik grid ko'rinishi 7 ustunni
> talab qiladi. Kompensatsiya: kataklar orasida oraliq (SC 2.5.8 "Spacing"
> istisnosi), va tanlangan kun tafsiloti alohida katta maydonda ko'rsatiladi.
> **Agar bu maqbul bo'lmasa**, muqobil: haftalik ko'rinish (7 ustun, kattaroq katak).
> — `11-ochiq-savollar.md`

### Foydalanuvchi amallari
- Oy almashtirish (swipe / tugma)
- Kun tanlash → tafsilot
- Sarlavhani bosish → yil/oy tez tanlash (bottom sheet)
- "Bugun" tugmasi → joriy sanaga qaytish

### Holatlar
- **Loading:** grid skeleton
- **Empty:** mavjud emas (kalendar har doim hisoblanadi)
- **Error:** sana konvertatsiya xatosi → ogohlantirish

> ⚠️ **MUHIM:** Hijriy sana hisoblash usuli (astronomik hisob yoki
> rasmiy ko'rish/ru'yat) — **tasdiqlanmagan qaror**. Ikki usul natijasi
> **1 kungacha farq qilishi mumkin**. — `10-MANBALAR-TASDIQ-UCHUN.md`
> Dizaynda bu farqni ko'rsatish uchun joy qoldirildi.
> **Diniy bayramlar V1.0 qamrovida ko'rsatilmagan** — qo'shilmadi.

---

# 06. ASMAUL HUSNA

### Foydalanuvchi qanday kiradi
"Ko'proq" tab yoki bosh sahifa gridi.

### Ekran tuzilishi — RO'YXAT
1. **App bar:** "Asmaul Husna" + qidiruv ikonkasi
2. **Kirish kartasi:** umumiy ma'lumot (qisqa)
3. **Ismlar ro'yxati** — har bir element:
   ```
   ┌────────────────────────────────────┐
   │ (1)   الرَّحْمَٰن            [chevron]│
   │       Ar-Rahman                    │
   │       [ma'nosi — bir qator]        │
   └────────────────────────────────────┘
   ```
   - Raqam dumaloq belgida (oltin ramka)
   - Arabcha ism: `ar-name` (katta, markazda yoki o'ngda)
   - Transliteratsiya: body
   - Element balandligi: ≥80px

### Ekran tuzilishi — TAFSILOT (ism kartasi)
1. **Arabcha ism** — eng katta element (`ar-name`, 38px)
   - Markazda, islomiy geometrik ramka ichida
2. **Transliteratsiya** (h2)
3. **Ma'nosi** (body-lg)
4. **Navigatsiya:** ‹ Oldingi · 7/99 · Keyingi ›
5. **Harakatlar:** nusxalash, ulashish

### Foydalanuvchi amallari
- Ro'yxatdan tanlash → tafsilot
- Tafsilotda swipe → oldingi/keyingi ism
- Qidiruv → ism bo'yicha filtr

### Holatlar
- **Loading:** ro'yxat skeleton (offline bo'lgani uchun deyarli ko'rinmaydi)
- **Empty (qidiruv):** "Hech narsa topilmadi" + qidiruvni tozalash
- **Error:** mavjud emas (lokal ma'lumot)

> ⚠️ **Ismlar ro'yxati va ma'nolari manbasi tasdiqlanmagan.**
> 99 ismning aniq ro'yxati manbalar orasida farq qiladi
> (Tirmiziy va Ibn Moja rivoyatlari farqli). — `10-MANBALAR-TASDIQ-UCHUN.md`
> **Dizaynda struktura tayyor; mazmun kiritilmadi.**

---

# 07. QUR'ON

**Qat'iy V1.0 chegarasi:** 114 sura · arabcha asl matn · sura/oyat/juz
navigatsiyasi · oxirgi o'qilgan joy · xatcho'plar · internetsiz o'qish.
**Audio YO'Q. Tarjima YO'Q.**

### Foydalanuvchi qanday kiradi
Bottom nav "Qur'on" tabi (eng tez kirish), yoki bosh sahifa / davom ettirish kartasi.

### Ekran 7.1 — QUR'ON BOSH EKRANI
1. **App bar:** "Qur'on" + qidiruv + xatcho'p ikonkalari
2. **Davom ettirish kartasi** (agar mavjud bo'lsa) — eng yuqorida
   - "Al-Baqara, 255-oyat" + "Davom ettirish" tugmasi
3. **Navigatsiya tablari:** `Suralar` | `Juzlar` | `Xatcho'plar`
4. **Suralar ro'yxati** (114 ta):
   ```
   ┌─────────────────────────────────────┐
   │ ◇1   Al-Fatiha        الفاتحة       │
   │      Makkiy · 7 oyat                │
   └─────────────────────────────────────┘
   ```
   - Raqam: islomiy 8-qirrali belgi ichida
   - Element balandligi: ≥72px

### Ekran 7.2 — JUZLAR TABI
30 ta juz ro'yxati: juz raqami + boshlanish joyi (sura, oyat)

### Ekran 7.3 — XATCHO'PLAR TABI
- Xatcho'plar ro'yxati: sura nomi, oyat raqami, qo'shilgan sana
- Swipe → o'chirish (**undo bilan**)
- Empty holati: "Xatcho'p yo'q" + tushuntirish

### Ekran 7.4 — O'QISH EKRANI (eng muhim)
1. **App bar** (scroll'da yashirinadi):
   - Sura nomi + oyat raqami
   - Harakatlar: xatcho'p, sozlamalar, juz ko'rsatkichi
2. **Sura sarlavhasi** (sura boshida):
   - Islomiy geometrik ramka ichida sura nomi (arabcha + o'zbekcha)
   - Ostida: Basmala (At-Tavba surasidan tashqari)
3. **Oyatlar** — ekranning asosiy qismi
   - Rejim: Mushaf yoki Oyat (sozlamada)
   - Oyat raqami dumaloq belgida
   - Fon: Sepia (standart) / Oq / Tungi
4. **Pastki navigatsiya paneli** (scroll'da yashirinadi):
   - ‹ Oldingi sura · Sura tanlash · Keyingi sura ›
5. **Progress indikatori:** sura bo'ylab o'qish progressi

### Foydalanuvchi amallari
| Amal | Natija |
|---|---|
| Vertikal scroll | Oyatlarni o'qish |
| Oyatni **uzoq bosish** | Kontekst menyu: xatcho'p / nusxalash / ulashish |
| Xatcho'p ikonkasi | Joriy oyatga xatcho'p (toast + undo) |
| Sozlamalar | Shrift o'lchami, rejim, fon, harakat |
| Sura nomini bosish | Sura tanlash (bottom sheet, qidiruv bilan) |
| Scroll to'xtashi | **Oxirgi o'qilgan joy avtomatik saqlanadi** |

### Ekran 7.5 — SURA TANLASH (bottom sheet)
- Qidiruv maydoni (sura nomi / raqami)
- 114 sura ro'yxati, tez scroll
- Hozirgi sura ajratilgan

### Ekran 7.6 — O'QISH SOZLAMALARI (bottom sheet)
- Shrift o'lchami: slayder (26/30/34/40) + **jonli namuna**
- Ko'rinish: Mushaf / Oyat (segment)
- Fon: Oq / Sepia / Tungi (3 ta namuna)
- Harakat ko'rsatish: switch
- Ekranni o'chirmaslik: switch

### Vizual iyerarxiya (o'qish ekranida)
**Oyat matni → oyat raqami → sura sarlavhasi → interfeys**
(Interfeys ataylab eng past darajada — T2 "Hurmat" tamoyili)

### Holatlar
- **Loading:** birinchi ochilishda skeleton (keyingi safar — darhol, offline)
- **Empty (xatcho'p):** tushuntirish + "Qanday qo'shish" ko'rsatmasi
- **Empty (qidiruv):** "Sura topilmadi"
- **Error:** matn bazasi xatosi → **jiddiy xato ekrani** (diniy matn
  noto'g'ri ko'rsatilgandan ko'ra ko'rsatilmagani afzal)
- **Offline:** normal holat — hech qanday banner yo'q

### Ekranlar xaritasi
```
07 Qur'on
├── Suralar (tab) ──→ O'qish ekrani
├── Juzlar (tab) ───→ O'qish ekrani
├── Xatcho'plar ────→ O'qish ekrani
└── O'qish ekrani
    ├── Sura tanlash (sheet)
    ├── O'qish sozlamalari (sheet)
    └── Oyat kontekst menyu (sheet)
```

> ⚠️ **Qur'on matni manbasi — eng muhim tasdiq.** `10-MANBALAR-TASDIQ-UCHUN.md`
> Prototipda **asl Qur'on matni ishlatilmadi**; faqat tipografik namuna.

---

# 08. DUOLAR

### Foydalanuvchi qanday kiradi
Bottom nav "Duolar" tabi.

### Ekran 8.1 — KATEGORIYALAR
1. **App bar:** "Duolar" + qidiruv
2. **Kategoriyalar gridi** (2 ustun) yoki ro'yxat
   - Har bir kategoriya: 3D ikonka + nom + duolar soni
   - Masalan: Ertalab/kechqurun · Ovqat · Safar · Uyqu · Masjid

### Ekran 8.2 — KATEGORIYA ICHIDAGI RO'YXAT
- Duolar ro'yxati: nom + qisqa tavsif + chevron
- Element balandligi ≥72px

### Ekran 8.3 — DUO O'QISH EKRANI
1. **Duo nomi** (h1) + qachon o'qilishi (caption)
2. **Arabcha matn** (`ar-dua`, 26px, line-height 2.0)
   - Yuqori kontrast, sepia/oq fon
3. **Transliteratsiya** (o'qilishi) — ixtiyoriy ko'rsatish
4. **Ma'nosi/tarjimasi**
5. **Manba ko'rsatkichi** (muhim!) — qaysi manbadan
6. **Harakatlar:** nusxalash · ulashish · shrift o'lchami

> **Diqqat:** Duolar moduliga **tarjima kiradi** (bu Qur'on modulidagi
> tarjima taqiqiga tegishli emas — u faqat Qur'on moduli uchun).
> Agar duolar uchun ham tarjima kerak bo'lmasa, ayting.

### Foydalanuvchi amallari
- Kategoriya → ro'yxat → duo
- Qidiruv (barcha duolar bo'ylab)
- Shrift o'lchamini o'zgartirish
- Nusxalash / ulashish

### Holatlar
- **Loading:** skeleton
- **Empty (qidiruv):** "Duo topilmadi"
- **Error:** lokal ma'lumot — deyarli yo'q

> ⚠️ **Duolar mazmuni va manbasi tasdiqlanmagan.**
> Har bir duo uchun **manba ko'rsatilishi shart** (dizaynda joy ajratildi).
> — `10-MANBALAR-TASDIQ-UCHUN.md`

---

# 09. NAMOZ O'RGATISH

### Foydalanuvchi qanday kiradi
"Ko'proq" tab yoki bosh sahifa gridi.

### Ekran 9.1 — MAVZULAR RO'YXATI
1. **App bar:** "Namoz o'rgatish"
2. **Progress kartasi:** "3/12 bo'lim o'rganildi" + progress chizig'i
3. **Bo'limlar ro'yxati** (ketma-ket, raqamlangan):
   ```
   ┌──────────────────────────────────┐
   │ ✓ 1  Namoz shartlari             │
   │ ● 2  Namoz vaqtlari              │  ← joriy
   │ ○ 3  Takbir                      │
   └──────────────────────────────────┘
   ```
   - Holat belgisi: tugallangan ✓ / joriy ● / tugallanmagan ○
   - **Faqat rang bilan emas** — shakl bilan ham farqlanadi

### Ekran 9.2 — BO'LIM / QADAM EKRANI
1. **Yuqorida:** qadam indikatori "4 / 12" + progress chizig'i
2. **Qadam sarlavhasi** (h1)
3. **Vizual ko'rsatma zonasi**
   - **Geometrik/sxematik tasvir** (jonli mavjudot tasvirisiz)
   - Namoz holati sxematik ko'rsatiladi
4. **Tushuntirish matni** (body-lg, 17px — uzun o'qish uchun)
5. **Arabcha matn** (agar bo'lsa) — `ar-dua` + transliteratsiya
6. **Manba ko'rsatkichi**
7. **Pastki navigatsiya:** ‹ Oldingi · Keyingi ›
   - Oxirgi qadamda: "Tugatish" tugmasi

### Vizual iyerarxiya
Qadam sarlavhasi → vizual ko'rsatma → tushuntirish → arabcha matn → navigatsiya

### Foydalanuvchi amallari
- Bo'limni tanlash → qadam ekrani
- Keyingi/oldingi qadam
- Swipe bilan qadam almashtirish
- Progress avtomatik saqlanadi

### Holatlar
- **Loading:** skeleton
- **Empty:** mavjud emas (kontent lokal)
- **Success:** bo'lim tugadi → tasdiq + keyingi bo'lim taklifi

> ⚠️ **ENG MUHIM OGOHLANTIRISH:** Namozni o'rgatish — **fiqhiy mazmun**.
> Mazhablar (hanafiy, shofe'iy, molikiy, hanbaliy) orasida **amaliy farqlar bor**.
> - Qaysi mazhab asosida? — **tasdiqlanmagan**
> - Qaysi manba (kitob, muallif)? — **tasdiqlanmagan**
> **Men hech qanday fiqhiy hukm yoki tushuntirish yozmadim.**
> Dizaynda faqat struktura va kontent joyi tayyorlandi.
> — `10-MANBALAR-TASDIQ-UCHUN.md`

---

# 10. TAHORAT O'RGATISH

### Foydalanuvchi qanday kiradi
"Ko'proq" tab yoki bosh sahifa gridi.

### Tuzilishi
**09-modul bilan bir xil ta'lim namunasi** (T4 "Yagona til" tamoyili):

### Ekran 10.1 — BO'LIMLAR RO'YXATI
09 bilan bir xil: progress kartasi + raqamlangan bo'limlar ro'yxati

### Ekran 10.2 — QADAM EKRANI
09 bilan bir xil tuzilma:
- Qadam indikatori → sarlavha → vizual sxema → tushuntirish → manba → navigatsiya

### Vizual farqi
- 3D ikonka: suv ko'zasi (ibriq)
- Vizual sxemalar: tahorat a'zolari **abstrakt/sxematik** ko'rsatiladi
  (jonli mavjudot tasvirisiz — masalan, faqat suv oqimi va tartib raqamlari)

### Holatlar
09 bilan bir xil.

> ⚠️ **Xuddi 09-modul kabi:** tahorat tartibi mazhablar orasida farq qiladi
> (farzlar va sunnatlar soni). **Mazhab va manba tasdiqlanmagan.**
> Fiqhiy mazmun yozilmadi. — `10-MANBALAR-TASDIQ-UCHUN.md`

---

## UMUMIY QOIDALAR (barcha modullar uchun)

### Ekranlar o'rtasidagi navigatsiya
- **Oldinga:** o'ngdan chapga slayd (240ms) + fade
- **Orqaga:** teskari + tizim orqaga imkoniyati (swipe / tugma)
- **Bottom sheet:** pastdan yuqoriga (240ms)
- **Tab almashish:** fade (180ms), slayd emas
- Har bir ekranda **orqaga qaytish yo'li aniq**

### Ma'lumotni saqlash
| Nima | Qachon |
|---|---|
| Qur'on oxirgi o'qilgan joy | Scroll to'xtaganda, avtomatik |
| Xatcho'plar | Darhol |
| O'qish sozlamalari | Darhol |
| Zikr hisobi | Har bosishda |
| Ta'lim progressi | Qadam tugaganda |
| Joylashuv | O'zgartirilganda |
