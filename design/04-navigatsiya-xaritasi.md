# 04 — NAVIGATSIYA XARITASI

**Holat:** Taklif — tab taqsimoti tasdiqlash kutilmoqda

---

## 1. TO'LIQ NAVIGATSIYA DARAXTI

```
HIDAYAT
│
├── [TAB 1] BOSH SAHIFA ..................... 01-modul
│   ├── Joylashuv tanlash ................... (bottom sheet)
│   └── → barcha 10 modulga to'g'ridan-to'g'ri kirish
│
├── [TAB 2] NAMOZ
│   ├── (sub-tab) Vaqtlar ................... 02-modul
│   │   ├── Kun navigatsiyasi ‹ ›
│   │   ├── Namoz tafsiloti ................. (bottom sheet)
│   │   └── Sozlamalar ...................... (ekran)
│   │       ├── Joylashuv
│   │       └── Hisoblash usuli
│   └── (sub-tab) Qibla ..................... 03-modul
│       └── "Kompas qanday ishlaydi?" ....... (bottom sheet)
│
├── [TAB 3] QUR'ON .......................... 07-modul
│   ├── (sub-tab) Suralar (114)
│   ├── (sub-tab) Juzlar (30)
│   ├── (sub-tab) Xatcho'plar
│   └── O'QISH EKRANI
│       ├── Sura tanlash .................... (bottom sheet)
│       ├── O'qish sozlamalari ............... (bottom sheet)
│       └── Oyat kontekst menyu ............. (bottom sheet)
│
├── [TAB 4] DUOLAR .......................... 08-modul
│   ├── Kategoriyalar
│   ├── Kategoriya ro'yxati
│   └── Duo o'qish ekrani
│       └── Shrift sozlamasi ................ (bottom sheet)
│
└── [TAB 5] KO'PROQ
    ├── Zikr tasbeh ......................... 04-modul
    │   ├── Zikr tanlash .................... (bottom sheet)
    │   └── Qayta boshlash tasdig'i ......... (dialog)
    ├── Islomiy kalendar .................... 05-modul
    │   └── Yil/oy tanlash .................. (bottom sheet)
    ├── Asmaul Husna ........................ 06-modul
    │   └── Ism tafsiloti ................... (ekran)
    ├── Namoz o'rgatish ..................... 09-modul
    │   └── Qadam ekrani .................... (ekran)
    ├── Tahorat o'rgatish ................... 10-modul
    │   └── Qadam ekrani .................... (ekran)
    └── Sozlamalar
        ├── Mavzu (Light / Dark / Tizim)
        ├── Til
        └── Ilova haqida + manbalar ro'yxati
```

---

## 2. NAVIGATSIYA CHUQURLIGI

| Daraja | Misol | Izoh |
|---|---|---|
| 0 | Tab ekranlari | Bottom nav bilan |
| 1 | Sura ro'yxati → O'qish | Orqaga tugmasi |
| 2 | O'qish → Sozlamalar sheet | Sheet yopiladi |
| 3 | — | **3 darajadan chuqur ketmaydi** |

> **Qoida:** Foydalanuvchi hech qachon 3 darajadan chuqurga tushmaydi.
> Har qanday moduldan bosh sahifaga **maksimum 2 ta teginish** bilan qaytadi.

---

## 3. KIRISH NUQTALARI MATRITSASI

Har bir modulga nechta yo'ldan kirish mumkin:

| Modul | Bosh sahifa | Bottom nav | Boshqa |
|---|---|---|---|
| 01 Bosh sahifa | — | ✅ Tab 1 | — |
| 02 Namoz vaqtlari | ✅ Hero karta | ✅ Tab 2 | — |
| 03 Qibla | ✅ Tezkor harakat | ✅ Tab 2 (sub) | — |
| 04 Zikr | ✅ Tezkor harakat | ✅ Tab 5 | — |
| 05 Kalendar | ✅ Grid + sana zonasi | ✅ Tab 5 | — |
| 06 Asmaul Husna | ✅ Grid | ✅ Tab 5 | — |
| 07 Qur'on | ✅ Grid + davom kartasi | ✅ Tab 3 | Xatcho'p |
| 08 Duolar | ✅ Grid | ✅ Tab 4 | — |
| 09 Namoz o'rgatish | ✅ Grid | ✅ Tab 5 | — |
| 10 Tahorat | ✅ Grid | ✅ Tab 5 | — |

**Natija:** barcha 10 modul bosh sahifadan **bitta teginish** bilan ochiladi.

---

## 4. O'TISH ANIMATSIYALARI

| O'tish turi | Animatsiya | Davomiylik |
|---|---|---|
| Tab → Tab | Fade | 180ms |
| Ekran → Ichki ekran | Slayd (o'ngdan) + fade | 240ms |
| Ichki → Orqaga | Slayd (chapga) + fade | 240ms |
| Bottom sheet ochilishi | Pastdan yuqoriga + backdrop fade | 240ms |
| Dialog | Scale 0.95→1 + fade | 180ms |
| Qur'on o'qish ekrani | Fade + nozik scale (hurmatli kirish) | 320ms |

**`prefers-reduced-motion: reduce`:** barcha o'tishlar → faqat opacity, 120ms.

---

## 5. ORQAGA QAYTISH XATTI-HARAKATI

| Joriy holat | Orqaga bosilganda |
|---|---|
| Tab 1 (Bosh sahifa) | Ilovadan chiqish (tasdiq bilan) |
| Tab 2-5 | **Tab 1 ga qaytadi** (ilovadan chiqmaydi) |
| Ichki ekran | Oldingi ekran |
| Bottom sheet ochiq | Sheet yopiladi |
| Dialog ochiq | Dialog yopiladi (destruktiv bo'lsa — bekor qilinadi) |
| Qur'on o'qish | Sura ro'yxatiga (**o'qilgan joy saqlanadi**) |

---

## 6. HOLATNI SAQLASH (state preservation)

Ilova yopilib, qayta ochilganda:

| Element | Tiklanadi? |
|---|---|
| Oxirgi ochilgan tab | ❌ Yo'q — har doim Bosh sahifa |
| Qur'on oxirgi o'qilgan joy | ✅ Ha — "Davom ettirish" kartasi orqali |
| Qur'on scroll pozitsiyasi | ✅ Ha (o'sha sura ichida) |
| Zikr hisobi | ✅ Ha |
| O'qish sozlamalari | ✅ Ha |
| Ta'lim progressi | ✅ Ha |
| Qidiruv matni | ❌ Yo'q |

> **Sabab (Bosh sahifa):** ilova ochilganda eng muhim ma'lumot —
> keyingi namoz vaqti. Shuning uchun har doim bosh sahifadan boshlanadi.
