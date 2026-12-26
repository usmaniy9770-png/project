# 11 — OCHIQ SAVOLLAR (qaror kutilmoqda)

Topshiriqda: *"Agar muhim masala bo'yicha qaror yetishmasa, taxmin qilish
o'rniga mendan so'ra."*

Quyida **taxmin qilmay, sizdan so'rayotgan** masalalar.

---

## A. LOYIHA HOLATI (eng birinchi javob kerak)

### A1. Mavjud kod qayerda? 🔴
Topshiriqda "mavjud 10 ta modul", "mavjud loyiha arxitekturasi",
"mavjud duo mazmunlari", "mavjud ta'limiy materiallar" deyilgan.

**Repozitoriyda faqat bitta `README.md` fayli bor** (1 qator).
Kod, modul, dizayn fayli — **yo'q**.

| Variant | Javob |
|---|---|
| Kod boshqa repozitoriyda | Manzilini bering → dizaynni unga moslashtiraman |
| Kod hali yozilmagan | Tasdiqlang → dizayn "noldan" sifatida qoladi (hozirgi holat) |
| Kontent (duo, ta'lim matnlari) boshqa joyda | Bering → struktura unga moslashtiriladi |

**Men hozir: "kod hali yo'q" deb qabul qildim** va 10 modulni
*tasdiqlangan qamrov spetsifikatsiyasi* sifatida dizayn qildim.

---

## B. TEXNOLOGIYA

### B1. Platforma va texnologiya qaysi? 🔴
Siz Flutter hujjatlarini manba sifatida berdingiz, lekin topshiriqda
*"Agar texnologiya bo'yicha mavjud loyiha qarori hali tasdiqlanmagan
bo'lsa, uni o'zingcha yakuniy qaror sifatida belgilama"* deb yozilgan.

**Men hech qanday texnologiyani tanlamadim.** Dizayn tokenlari
texnologiyadan mustaqil (JSON) formatda berildi.

| Savol | Javob kerak |
|---|---|
| Flutter? React Native? Nativ (Kotlin/Swift)? | ☐ |
| Android + iOS ikkalasi? Faqat Android? | ☐ |
| Minimal qo'llab-quvvatlanadigan versiya? | ☐ |

### B2. Dizayn fayllari qaysi formatda kerak?
Hozir: Markdown hujjatlar + JSON tokenlar + HTML prototip.

| Variant | Kerakmi? |
|---|---|
| Figma fayli | ☐ |
| HTML/CSS prototip (hozir tayyor) | ✅ |
| Flutter theme kodi | ☐ (texnologiya tasdiqlanmagani uchun yozilmadi) |
| PDF spetsifikatsiya | ☐ |

---

## C. NAVIGATSIYA TUZILISHI

### C1. 5 ta tab taqsimoti to'g'rimi? 🔴
10 modulni 5 ta tabga joyladim (maksimum 5 — UX standarti):

```
Bosh sahifa · Namoz (02+03) · Qur'on · Duolar · Ko'proq (04,05,06,09,10)
```

| Savol | Javob |
|---|---|
| Bu taqsimot maqbulmi? | ☐ |
| Boshqa modul tabda bo'lishi kerakmi? | ☐ |
| Masalan: Zikr alohida tabda bo'lsinmi? | ☐ |

---

## D. FUNKSIYA CHEGARALARI (men qo'shmadim, so'rayman)

Quyidagilar topshiriqda **aniq ko'rsatilmagan**. Men ularni
**qo'shmadim**, lekin aniqlik kerak:

| # | Funksiya | Holati | Savol |
|---|---|---|---|
| D1 | **Namoz vaqti eslatmasi (notification)** | Qo'shilmadi | Namoz vaqtlari moduliga eslatma kiradimi? Dizaynda joy qoldirildi |
| D2 | **Azon ovozi** | Qo'shilmadi | Audio umuman bormi? (Qur'on audio taqiqlangan, lekin azon?) |
| D3 | **Qur'on matn bo'yicha qidiruv** | Faqat sura nomi bo'yicha qidiruv qo'shildi | Oyat matni ichidan qidiruv kerakmi? |
| D4 | **Dark mode** | Dizayn qilindi | Kerakmi, yoki faqat light? |
| D5 | **Til tanlash** | Faqat o'zbekcha deb qabul qildim | Rus/ingliz tili bormi? |
| D6 | **Lotin/kirill almashinuvi** | Faqat lotin deb qabul qildim | Kirill varianti kerakmi? |
| D7 | **Onboarding ekranlari** | Dizayn qilinmadi | Birinchi ishga tushirish ekranlari kerakmi? |
| D8 | **Sozlamalar ekrani** | Minimal dizayn qilindi | To'liq kerakmi? |
| D9 | **Zikr tarixi/statistikasi** | Faqat "bugungi son" qo'shildi | Haftalik/oylik tarix kerakmi? |
| D10 | **Duolar uchun tarjima** | Kiritildi (Qur'on taqiqi faqat Qur'onga tegishli deb tushundim) | To'g'rimi? |

> **D1, D2, D5, D6, D7 — bular V1.0 qamrovini o'zgartiradi.**
> Shuning uchun men ularni o'zimcha qo'shmadim.

---

## E. DIZAYN PARAMETRLARI (variantlar berildi, tanlov kerak)

| # | Parametr | Variantlar | Mening tavsiyam |
|---|---|---|---|
| E1 | Asosiy yashil rang | A `#0F6B4F` · B `#0B5540` · C `#116B45` | **A** |
| E2 | Lotin shrifti | Inter · Manrope · Plus Jakarta Sans | **Inter** |
| E3 | Qur'on arabcha shrifti | KFGQPC · Amiri Quran · Scheherazade New | **Amiri Quran** (ochiq litsenziya) |
| E4 | Duo arabcha shrifti | Amiri · Scheherazade · Noto Naskh | **Amiri** |
| E5 | 3D ikonka uslubi | A: Soft Clay · B: Glass+Metal · C: Isometric Line | **A** |
| E6 | Ikonka ishlab chiqarish | A: Blender render · B: Tayyor pack · C: Vektor soxta-3D | **A** |
| E7 | Qur'on standart ko'rinishi | Mushaf · Oyat ro'yxati | **Oyat** |
| E8 | Qur'on standart foni | Oq · Sepia · Tungi | **Sepia** |

---

## F. VIZUAL/DINIY NOZIK MASALALAR

### F1. Duolar ikonkasi 🔴
"Ochiq kaft" tasviri jonli mavjudot tasviri masalasiga tegishi mumkin.
Men **to'liq abstrakt geometrik shakl** taklif qildim (anatomiyasiz).

| Variant | Maqbulmi? |
|---|---|
| Abstrakt "kosa/nur" shakli | ☐ |
| Ochiq kitob + nur | ☐ |
| Abstrakt nur gullari | ☐ |

### F2. Ta'lim modullaridagi vizual ko'rsatmalar 🔴
Namoz va tahorat o'rgatishda **holatlarni qanday ko'rsatish** kerak?

| Variant | Izoh |
|---|---|
| Sxematik/geometrik (men tanlagan) | Jonli mavjudot tasvirisiz, abstrakt |
| Siluet | Odam shakli, lekin yuzsiz |
| Fotosurat/illyustratsiya | **Men taklif qilmadim** — diniy nozik masala |
| Faqat matn | Eng xavfsiz, lekin o'rganish qiyinroq |

**Men "sxematik/geometrik" variantni tanladim.** Tasdiqlang yoki o'zgartiring.

### F3. Kalendar katak o'lchami 🔴
7 ustunli oylik gridda katak 360px ekranda **~39px** bo'ladi.
Bu WCAG SC 2.5.8 (AA, 24px) dan o'tadi, lekin SC 2.5.5 (AAA, 44px) va
Flutter 48px tavsiyasidan past.

| Variant | Izoh |
|---|---|
| Oylik grid, ~39px katak (men tanlagan) | Tanish ko'rinish; AA bajariladi, AAA yo'q |
| Haftalik ko'rinish, ~48px katak | Barcha mezonlar bajariladi, lekin oyni bir qarashda ko'rib bo'lmaydi |
| Oylik grid + kattaroq "tanlangan kun" maydoni | Murosa (hozirgi yechim) |

**Tasdiqlang yoki o'zgartiring.**

### F4. Ka'ba tasviri
Qibla modulida Ka'ba **abstrakt kub shakli** sifatida ko'rsatildi
(fotosurat emas). Maqbulmi?

---

## G. MONETIZATSIYA VA SERVER

Topshiriqda: *"Yangi monetizatsiya tizimi kiritma"*, *"Server, akkaunt
yoki boshqa majburiy imkoniyatlarni o'zingcha belgilama"*.

**Men hech qanday monetizatsiya, akkaunt yoki server talabini
dizaynga kiritmadim.** Tasdiqlash uchun:

| Element | Holati |
|---|---|
| Reklama | ❌ Dizaynda yo'q |
| Premium/obuna | ❌ Dizaynda yo'q |
| Akkaunt/ro'yxatdan o'tish | ❌ Dizaynda yo'q |
| Server sinxronizatsiyasi | ❌ Dizaynda yo'q |
| **Joylashuv (GPS)** | ⚠️ Namoz vaqtlari va qibla uchun **zarur** — lekin qo'lda shahar tanlash muqobili ham dizayn qilindi |
| **Internet** | ⚠️ Faqat namoz vaqtlarini yangilash uchun; qolgan hammasi offline |

---

## H. JAVOB BERISH TARTIBI (tavsiya)

Eng muhimlari birinchi:

1. **A1** — kod qayerda? (butun dizayn kontekstiga ta'sir qiladi)
2. **10-hujjatdagi manbalar** — diniy mazmun (eng uzun jarayon)
3. **F1, F2** — vizual/diniy nozik masalalar
4. **C1** — navigatsiya taqsimoti
5. **E1–E8** — dizayn parametrlari
6. **D1–D10** — funksiya chegaralari
7. **B1** — texnologiya

## Yangilanish: D1/D2 (foydalanuvchi qarori)
- **D1 Namoz vaqtida xabar berish:** qo'shildi (Vaqt sozlamalari → Eslatma; standart o'chiq; 5 namoz alohida tanlanadi). Mahalliy bildirishnoma, internet kerak emas.
- **Ovozlar:** Tizim ovozi, 6 ta sintez qilingan ohang (`tools/sounds/make_tones.py`), Ovozsiz. Har birini eshitib ko'rish mumkin.
- **D2 Azon:** foydalanuvchi yuborgan yozuv (4:50) bildirishnoma uchun uzun (iOS 30 s gacha). **30 soniyadan qisqa, to'liq azon fayllari** kelgach ro'yxatga qo'shiladi.
