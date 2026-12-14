# 07 — 3D IKONKA VIZUAL TIZIMI

**Holat:** Taklif — uslub varianti tasdiqlash kutilmoqda

---

## 1. ASOSIY QOIDA

Tasdiqlangan: **Professional 3D UI Icons**.

> **Eng muhim talab:** barcha ikonkalar **bitta sahnada, bitta rassom
> tomonidan, bir kunda** yaratilgandek ko'rinishi shart.
> Turli to'plamlarni aralashtirish — bu dizaynni darhol "arzon" qiladi.

---

## 2. USLUB VARIANTLARI (tanlovingiz kerak)

| Variant | Uslub nomi | Tavsifi | Mos keladi |
|---|---|---|---|
| **A (tavsiya)** | **Soft Clay / Matte 3D** | Yumshoq, yarim-mat sirt; yumaloqlashtirilgan qirralar; nozik soya. "Claymorphism"ning vazmin, premium varianti | Sokin, hurmatli ohang (T1, T2 tamoyillari) |
| **B** | **Glass + Metal** | Shaffof shisha + oltin metall detal; yuqori yaltirash | Hashamatli, lekin diqqatni tortadi; diniy kontekstda "og'ir" ko'rinishi mumkin |
| **C** | **Isometric Line-3D** | Yupqa chiziqli izometrik, minimal hajm | Eng yengil, lekin "premium 3D" talabini to'liq qoplamaydi |

> **TAVSIYA: Variant A (Soft Clay / Matte 3D).**
> Sabab: dizayn tamoyillari T1 (Sokinlik) va T2 (Hurmat) bilan eng mos.
> Yaltiroq shisha/metall (B) ibodat konteksti uchun ortiqcha "reklama" his
> beradi. C esa "Premium" talabini bajarmaydi.
> **Quyidagi spetsifikatsiya Variant A asosida.**

---

## 3. TEXNIK SPETSIFIKATSIYA (Variant A)

### 3.1 Sahna va yorug'lik — barcha ikonka uchun BIR XIL

| Parametr | Qiymat |
|---|---|
| **Asosiy yorug'lik (key light)** | Yuqori-chap, **135°** azimut, 45° balandlik |
| To'ldiruvchi (fill light) | Pastki-o'ng, 20% intensivlik |
| Ambient occlusion | Yumshoq, 15% |
| Kamera | Ortografik-yaqin perspektiva, **30° pastga qarash** |
| Soya | Yumshoq, pastga-o'ngga, 12% opacity, 8px blur |

> ⚠️ Yorug'lik yo'nalishi **hech qachon ikonkadan ikonkaga o'zgarmaydi.**
> Bu eng ko'p uchraydigan nomuvofiqlik sababi.

### 3.2 Material

| Parametr | Qiymat |
|---|---|
| Sirt | Yarim-mat (roughness ~0.6) |
| Metall darajasi | **0** (metall emas) |
| Qirra radiusi | Umumiy o'lchamning ~8% (yumaloqlashtirilgan) |
| Shaffoflik | Yo'q |

### 3.3 Rang oilasi — qat'iy cheklangan

Har bir ikonka **faqat shu ranglardan** foydalanadi:

| Rol | HEX | Qo'llanishi |
|---|---|---|
| Asosiy hajm | `#0F6B4F` → `#148A66` (gradient) | Ikonkaning asosiy tanasi |
| Chuqur soya | `#073B2D` | Soyali yuzalar |
| Yorqin yuza | `#3FB88B` | Yorug'lik tushgan yuzalar |
| Oltin urg'u | `#C9A227` → `#A8820F` | **Faqat bitta detal** (≤15% maydon) |
| Neytral detal | `#F7F9F7` | Oq detal (varaq, sahifa) |

> **Oltin qoidasi:** har bir ikonkada oltin **faqat bitta elementda** va
> umumiy maydonning **15% dan oshmasligi** kerak.

### 3.4 O'lchamlar

| Kontekst | O'lcham | Eksport |
|---|---|---|
| Bosh sahifa katta karta | 56×56px | 1x/2x/3x = 56/112/168 |
| Bosh sahifa kichik karta | 40×40px | 40/80/120 |
| Bottom navigation | 28×28px | 28/56/84 |
| Ro'yxat elementi | 24×24px | 24/48/72 |
| Empty state illyustratsiya | 96×96px | 96/192/288 |

**Canvas qoidasi:** ikonka canvas'ning **84%** ini egallaydi, atrofida 8%
bo'sh joy (optik tenglik uchun).

### 3.5 Format

| Maqsad | Format |
|---|---|
| Asosiy | **PNG**, shaffof fon, 1x/2x/3x |
| Fallback / kichik o'lcham | **SVG** (tekis, monoxrom variant) |
| Bottom nav nofaol holat | SVG monoxrom (`ink-500`) |

> Bottom navigation'da: **faol** = to'liq rangli 3D PNG;
> **nofaol** = monoxrom SVG. Bu ham vizual farqni kuchaytiradi
> (SC 1.4.1 — faqat rangga tayanmaslik).

---

## 4. 10 MODUL IKONKASI — KONSEPSIYA

Har bir ikonka **geometrik/predmetli**, jonli mavjudotsiz:

| # | Modul | Ikonka konsepsiyasi | Oltin detal |
|---|---|---|---|
| 01 | Bosh sahifa | 8 qirrali islomiy yulduz (girih tugun) | Markaziy nuqta |
| 02 | Namoz vaqtlari | Mehrob shakli + ichida quyosh/oy farqi | Ufq chizig'i |
| 03 | Qibla kompas | Dumaloq kompas + Ka'ba kub shakli (abstrakt) | Strelka uchi |
| 04 | Zikr tasbeh | Tasbeh donalari halqasi (33 dona abstrakt) | Ajratuvchi dona |
| 05 | Islomiy kalendar | Kalendar varaq + hilol (yangi oy) | Hilol |
| 06 | Asmaul Husna | Ochilgan gul shaklidagi 99 qirra / medalyon | Markaziy ramka |
| 07 | Qur'on | Ochiq kitob + ustida nur | Sahifa chekkasi |
| 08 | Duolar | Ikki ochiq kaft **abstrakt geometrik shaklda** (barmoqsiz, ramziy kosa) | Nur nuqtasi |
| 09 | Namoz o'rgatish | Namozlik (sajdagoh) + mehrob naqshi | Naqsh chizig'i |
| 10 | Tahorat o'rgatish | Suv ko'zasi (ibriq) + tomchi | Ko'za bandi |

> ⚠️ **08 (Duolar) uchun eslatma:** "ochiq kaft" tasviri jonli mavjudot
> tasviri masalasiga tegishi mumkin. Shuning uchun **to'liq abstrakt,
> geometrik "kosa/nur" shakli** taklif qilindi — qo'l anatomiyasiz.
> Agar bu ham maqbul bo'lmasa, muqobil: **ochiq kitob + nur** yoki
> **abstrakt nur gullari**. — `11-ochiq-savollar.md`

---

## 5. ISHLAB CHIQARISH YO'LI (production)

Ikonkalarni qanday yaratish kerak — uch variant:

| Variant | Usul | Afzalligi | Kamchiligi |
|---|---|---|---|
| **A (tavsiya)** | 3D dasturda modellash (Blender) + bitta sahnadan render | **Mutlaq muvofiqlik kafolati** — bitta sahna, bitta yorug'lik | Vaqt/byudjet talab qiladi |
| B | Professional 3D icon pack sotib olish | Tez | Aniq 10 modulga mos ikonka topilmaydi; uslub buziladi |
| C | Vektorda soxta-3D (gradient + soya) | Arzon, yengil | "Haqiqiy 3D" emas; premium talabini qisman bajaradi |

> **TAVSIYA: Variant A.** Bitta Blender sahnasi yaratiladi (yorug'lik, kamera,
> material tayyor), 10 ta model shu sahnaga qo'yib render qilinadi.
> Bu yagona uslubni **texnik jihatdan kafolatlaydi**.
> Prototipda ikonkalar CSS bilan taqlid qilingan (placeholder) —
> yakuniy ikonkalar render qilinishi kerak.

---

## 6. MUVOFIQLIK TEKSHIRUVI

10 ta ikonka tayyor bo'lgach:

- [ ] Hammasini yonma-yon qo'yib ko'rish — biri ajralib turmasligi kerak
- [ ] Soyalar bir yo'nalishda
- [ ] Yorqin yuzalar bir yo'nalishda (yuqori-chap)
- [ ] Optik og'irlik teng (biri "og'irroq" ko'rinmasin)
- [ ] Oltin miqdori hammasida taxminan teng
- [ ] 24px da ham tanib bo'ladi (eng kichik holat)
- [ ] Grayscale'da farqlanadi
- [ ] Jonli mavjudot tasviri yo'q
