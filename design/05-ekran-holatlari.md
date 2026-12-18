# 05 — EKRAN HOLATLARI (Loading / Empty / Error / Success)

**Holat:** Taklif — tasdiqlash kutilmoqda

---

## 1. UMUMIY QOIDALAR

### 1.1 Loading — davomiylikka qarab tanlanadi

| Davomiylik | Yechim | Sabab |
|---|---|---|
| **< 100ms** | **Hech narsa** | Indikator ko'rsatish miltillash (flicker) hosil qiladi |
| 100ms – 1s | Inline spinner (16px) | Yengil, joyni o'zgartirmaydi |
| **> 1s** | **Skeleton** | Kontent shaklini oldindan ko'rsatadi |
| > 10s | Skeleton + "Hali ham yuklanmoqda…" | Foydalanuvchi adashmasligi uchun |

> **Qoida:** Skeleton **haqiqiy kontent shaklini** takrorlaydi — umumiy
> kulrang to'rtburchak emas.

### 1.2 Error — uch qoida
1. **Foydalanuvchini ayblamaydi** ("Siz xato qildingiz" ❌)
2. **Har doim chiqish yo'li beradi** (Qayta urinish / Muqobil amal)
3. **Nima bo'lganini aniq aytadi** ("Xatolik yuz berdi" ❌ → "Joylashuv aniqlanmadi")

### 1.3 Empty — har doim harakatga undaydi
Bo'sh ekran = yo'l ko'rsatish imkoniyati, "hech narsa yo'q" xabari emas.

### 1.4 Offline
Offline — **xato emas**. Qur'on, duolar, zikr, kalendar, Asmaul Husna,
ta'lim modullari offline **to'liq ishlaydi** → hech qanday banner ko'rsatilmaydi.
Faqat namoz vaqtlari va qibla joylashuvga bog'liq.

---

## 2. MODUL BO'YICHA HOLATLAR

### 01 — BOSH SAHIFA

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Hero karta skeleton + 6 ta namoz ustuni skeleton. Modul gridi **darhol** ko'rinadi (lokal) |
| **Empty** | Joylashuv yo'q → hero karta o'rnida: "Namoz vaqtlari uchun joylashuvni tanlang" + tugma. Modullar baribir ko'rinadi |
| **Error** | Keshlangan vaqtlar + sariq banner: "Vaqtlar yangilanmadi · Oxirgi: 14-dek 06:12" + "Qayta urinish" |
| **Success** | Pull-to-refresh → qisqa yashil toast "Yangilandi" |

### 02 — NAMOZ VAQTLARI

| Holat | Ko'rinishi |
|---|---|
| **Loading** | 6 ta qator skeleton (aniq qator balandligida) |
| **Empty** | Joylashuv tanlanmagan → markazda 3D ikonka + "Joylashuvni tanlang" + asosiy tugma |
| **Error (joylashuv)** | "Joylashuvni aniqlab bo'lmadi" + 2 ta yo'l: "Qayta urinish" · "Shaharni qo'lda tanlash" |
| **Error (ruxsat yo'q)** | "Joylashuvga ruxsat berilmagan" + "Sozlamalarni ochish" · "Shaharni qo'lda tanlash" |
| **Offline** | Keshlangan vaqtlar + ixcham yozuv: "Oxirgi yangilanish: …" (banner emas) |

### 03 — QIBLA KOMPAS

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Kompas konturi (to'liq emas) + "Kalibrovka qilinmoqda…" |
| **Error (sensor yo'q)** | Kompas o'rniga: katta burchak raqami (`243°`) + "Qurilmangizda kompas sensori yo'q. Yo'nalishni burchak bo'yicha aniqlang" |
| **Error (magnit xalaqit)** | **Qizil banner** + ikonka: "Magnit xalaqit aniqlandi. Metall buyumlardan uzoqlashing" + kompas kulrang holatda |
| **Warning (kalibrovka)** | Sariq banner: "Telefonni 8 shaklida harakatlantiring" + animatsiyali ko'rsatma |
| **Success** | Qibla to'g'rilandi → halqa yashil + haptik + ikonka + ovozli e'lon |

> **T3 "Aniqlik" tamoyili:** past aniqlikda kompas **ataylab** kulrang
> ko'rsatiladi — noto'g'ri yo'nalishni ishonchli qilib ko'rsatish mumkin emas.

### 04 — ZIKR TASBEH

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Yo'q (darhol ishlaydi) |
| **Empty** | Hisob = 0 → markazda "0" + ostida ixcham yozuv "Boshlash uchun bosing" |
| **Success (nishon)** | Progress halqasi to'ladi + haptik + "33 ✓" belgisi + yumshoq animatsiya |
| **Tasdiq (reset)** | Dialog: "Hisobni qayta boshlash?" · "Joriy hisob: 27" · [Bekor qilish] [Qayta boshlash] |
| **Undo** | Reset'dan keyin toast: "Hisob qayta boshlandi" + "Bekor qilish" (5s) |

### 05 — ISLOMIY KALENDAR

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Grid skeleton (7×6 katak) |
| **Empty** | Yo'q — kalendar har doim hisoblanadi |
| **Error** | Sana konvertatsiya xatosi → "Sanani hisoblab bo'lmadi" + "Bugunga qaytish" |
| **Warning** | Hijriy sana usuli farqi haqida ixcham yozuv (agar tasdiqlansa) |

### 06 — ASMAUL HUSNA

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Ro'yxat skeleton (lokal — deyarli ko'rinmaydi) |
| **Empty (qidiruv)** | 3D ikonka + "«ismlar» bo'yicha hech narsa topilmadi" + "Qidiruvni tozalash" |
| **Error** | Yo'q (lokal ma'lumot) |

### 07 — QUR'ON

| Holat | Ko'rinishi |
|---|---|
| **Loading (birinchi)** | Sura ro'yxati skeleton |
| **Loading (o'qish)** | Oyat skeleton — **arabcha qator balandligida** (63px) |
| **Empty (xatcho'p)** | 3D kitob ikonkasi + "Xatcho'plar yo'q" + "Oyatni uzoq bosib xatcho'p qo'shing" + "Qur'onni ochish" tugmasi |
| **Empty (qidiruv)** | "Sura topilmadi" + qidiruvni tozalash |
| **Error (matn bazasi)** | **Jiddiy xato ekrani:** "Qur'on matnini yuklab bo'lmadi" + "Qayta urinish". **Qisman/buzilgan matn KO'RSATILMAYDI** |
| **Success (xatcho'p)** | Toast: "Xatcho'p qo'shildi · Al-Baqara 255" + "Bekor qilish" (5s) |
| **Offline** | **Normal holat** — hech qanday indikator yo'q |

> ⚠️ **Eng muhim qoida:** Qur'on matni yuklanmasa — **bo'sh/xato ekran
> ko'rsatiladi**, qisman matn emas. Noto'g'ri diniy matn ko'rsatishdan
> ko'ra hech narsa ko'rsatmaslik afzal.

### 08 — DUOLAR

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Kategoriya kartalari skeleton |
| **Empty (qidiruv)** | "Duo topilmadi" + qidiruvni tozalash |
| **Error** | Lokal — deyarli yo'q |
| **Success (nusxalash)** | Toast: "Nusxalandi" |

### 09 / 10 — NAMOZ VA TAHORAT O'RGATISH

| Holat | Ko'rinishi |
|---|---|
| **Loading** | Bo'limlar ro'yxati skeleton |
| **Empty** | Yo'q (lokal kontent) |
| **Success (bo'lim)** | Tasdiq: "1-bo'lim tugatildi ✓" + "Keyingi bo'lim" tugmasi |
| **Success (modul)** | Tugallanish ekrani: progress 100% + bo'limlar ro'yxatiga qaytish |

---

## 3. TOAST / SNACKBAR QOIDALARI

| Parametr | Qiymat |
|---|---|
| Joylashuv | Pastda, bottom nav'dan 8px yuqorida |
| Davomiylik | 4s (undo bilan: 5s) |
| Yopilishi | Swipe yoki avtomatik |
| Maksimum | Bir vaqtda **1 ta** |
| Undo talab qilinadigan amallar | Xatcho'p o'chirish, zikr reset, progress tozalash |

---

## 4. DESTRUKTIV AMALLAR

Quyidagi amallar **tasdiq talab qiladi**:

| Amal | Tasdiq turi | Undo |
|---|---|---|
| Xatcho'pni o'chirish | Yo'q (darhol) | ✅ Toast'da 5s |
| Barcha xatcho'plarni o'chirish | **Dialog** | ❌ |
| Zikr hisobini qayta boshlash | **Dialog** | ✅ Toast'da 5s |
| Ta'lim progressini tozalash | **Dialog** | ❌ |

**Dialog qoidasi:** tugma matni **aniq harakatni** bildiradi —
"OK" ❌ → "Xatcho'plarni o'chirish" ✅
