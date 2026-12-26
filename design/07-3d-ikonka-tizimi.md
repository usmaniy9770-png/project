# 07 — 3D IKONKA VIZUAL TIZIMI

**Holat:** 2-tahrir — **rangli ikonkalar** (sizning ko'rsatmangiz bo'yicha)
**O'zgarish:** 1-tahrirdagi yashil-monoxrom ikonkalar rad etildi.
Endi har bir modul **o'z rangiga** ega. Tayyor fayl: `prototype/icons.svg`

---

## 1. ASOSIY QOIDA

Tasdiqlangan: **Professional 3D UI Icons**.

> **Eng muhim talab:** barcha ikonkalar **bitta sahnada, bitta rassom
> tomonidan, bir kunda** yaratilgandek ko'rinishi shart.
> Turli to'plamlarni aralashtirish — bu dizaynni darhol "arzon" qiladi.

---

## 2. TANLANGAN USLUB: RANGLI "SOFT 3D APP TILE"

Ikonkalar **yumaloq plitka (app tile)** shaklida:
- Plitka: 60×60 (64 canvas ichida), burchak radiusi 17 — iOS/Android app ikonka ritmi
- Ustida: diagonal gradient (yuqori-chap yorqin → pastki-o'ng to'q)
- Yuqori qismda: yorug'lik yaltirashi (ellips, oq, 42% → 0%)
- Pastki-o'ngda: yumshoq soya (radial, qora 26% → 0%)
- Chekkada: 1px oq ichki chegara (26% opacity) — "shisha qirrasi" effekti
- Ikonka ostida: `drop-shadow(0 2px 5px rgba(11,46,34,.22))`

Bu uslub **premium va rangli**, lekin tajovuzkor emas — ibodat konteksti uchun mos.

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

### 3.3 Rang tizimi — har bir modul o'z rangida

**Yangi qoida:** ikonkalar monoxrom emas. Har bir modul o'z rang oilasiga ega,
shuning uchun ro'yxatda va navigatsiyada **darhol farqlanadi**.

| # | Modul | Plitka gradienti | Rang oilasi |
|---|---|---|---|
| 01 | Bosh sahifa | `#34C892` → `#0F8C63` → `#065640` | Zumrad |
| 02 | Namoz vaqtlari | `#53D9C6` → `#149A96` → `#0A5F66` | Teal |
| 03 | Qibla | `#7AA4F7` → `#3A5FC9` → `#1E3287` | Ko'k |
| 04 | Zikr | `#BE93EA` → `#7D52C6` → `#4A2983` | Siyoh binafsha |
| 05 | Kalendar | `#FFA587` → `#E4604A` → `#A0302A` | Marjon |
| 06 | Asmaul Husna | `#F8D578` → `#DBA62E` → `#946A0F` | Oltin |
| 07 | Qur'on | `#45CE98` → `#0F7A57` → `#064632` | To'q zumrad |
| 08 | Duolar | `#86D8F8` → `#2F9AD6` → `#145889` | Osmoniy |
| 09 | Namoz o'rgatish | `#66C684` → `#218A4C` → `#0C4E27` | O't yashil |
| 10 | Tahorat | `#74E3DC` → `#1FA8B1` → `#0A6271` | Akva |

> **Yashil ustunligi saqlanadi:** 10 ta ikonkadan **4 tasi yashil oilada**
> (01, 07, 09 va qisman 02/10), va eng muhim modullar — Bosh sahifa va
> Qur'on — aynan yashil. Qolgan ranglar farqlash uchun.

### Detal palitrasi — BARCHA ikonkada bir xil

Bu tizimni ushlab turadi. Plitka rangi har xil, lekin ustidagi detallar bir xil:

| Rol | Gradient | Qo'llanishi |
|---|---|---|
| Krem detal | `#FFFDF4` → `#E4DAC0` | Asosiy shakl (kitob, ko'za, namozlik) |
| Oltin urg'u | `#FFEDB4` → `#E9BF52` → `#A67814` | Urg'u detal (≤20% maydon) |
| Oq detal | `#FFFFFF` → `#D8E7E0` | Sahifa, kompas yuzasi |
| Suv | `#E2FAFF` → `#63C2DE` | Faqat 10-modulda |
| To'q siyoh | `#2C4A3E` → `#0C2A1E` | Ka'ba kubi |

### 3.4 O'lchamlar

| Kontekst | O'lcham |
|---|---|
| Empty state illyustratsiya | 96×96px |
| Bosh sahifa katta karta | 56×56px |
| Tezkor harakat / davom kartasi | 40×40px |
| Bottom navigation | 28×28px |
| Ro'yxat elementi | 24×24px |

> SVG bo'lgani uchun eksport o'lchamlari kerak emas — bitta fayl barcha o'lchamda ishlaydi.

**Canvas qoidasi:** ikonka canvas'ning **84%** ini egallaydi, atrofida 8%
bo'sh joy (optik tenglik uchun).

### 3.5 Format

| Maqsad | Format |
|---|---|
| Asosiy | **SVG** (`icons.svg`, `<symbol>` + `<use>`) |
| Bottom nav nofaol holat | Xuddi shu SVG, `filter: grayscale(1)` + 45% opacity |
| Agar fotorealistik 3D tanlansa | PNG 1x/2x/3x qo'shiladi |

> Bottom navigation'da: **faol** = to'liq rangli ikonka;
> **nofaol** = monoxrom (kulrang) variant. Bu vizual farqni kuchaytiradi
> (SC 1.4.1 — faqat rangga tayanmaslik), chunki farq rang + to'yinganlik +
> yorliq weight orqali bir vaqtda beriladi.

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
| 08 | Duolar | **Abstrakt nur kosasi** — yarim doira + yuqorida nur nuqtasi va shu'lalar (qo'l anatomiyasi YO'Q) | Nur nuqtasi va shu'lalar |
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

### Hozirgi holat: SVG ikonkalar TAYYOR

`prototype/icons.svg` faylida **10 ta ikonka ishlab chiqildi va ishlatilmoqda**.

| Xususiyat | Holati |
|---|---|
| Format | SVG (vektor) — har qanday o'lchamda aniq |
| Hajmi | ~9 KB (barcha 10 ta birga) |
| 24px da tanilishi | ✅ Tekshirildi |
| Oq fonda | ✅ Tekshirildi |
| To'q fonda | ✅ Tekshirildi |
| Yagona yorug'lik | ✅ Barchasida 135° |

### Agar chuqurroq 3D kerak bo'lsa

Agar siz **fotorealistik** 3D (haqiqiy render) xohlasangiz, xuddi shu 10 ta
shakl Blender'da modellanadi:
- Bitta sahna, bitta yorug'lik (135°), bitta kamera
- Materiallar yuqoridagi rang jadvalidan olinadi
- PNG 1x/2x/3x eksport

**Lekin bu shart emas** — hozirgi SVG ikonkalar vektor bo'lgani uchun
har qanday ekranda aniq, hajmi kichik va rangi kodda oson o'zgartiriladi.
**Qaysi birini xohlaysiz — ayting.**

---

## 6. MUVOFIQLIK TEKSHIRUVI

10 ta ikonka tayyor bo'lgach:

- [x] Hammasini yonma-yon qo'yib ko'rish — rang har xil, lekin uslub bir xil
- [x] Soyalar bir yo'nalishda (135°)
- [x] Yorqin yuzalar bir yo'nalishda (yuqori-chap)
- [x] Optik og'irlik teng
- [x] 24px da ham tanib bo'ladi — tekshirildi
- [x] Oq va to'q fonda ishlaydi — tekshirildi
- [x] Jonli mavjudot tasviri yo'q
- [x] **Grayscale'da farqlanadi** — tekshirildi: 10 ta ikonka rangsiz holatda ham
      faqat shakli bilan farqlanadi (SC 1.4.1 ✅). Rang — qo'shimcha belgi, yagona belgi emas.
