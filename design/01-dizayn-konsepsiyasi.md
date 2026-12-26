# 01 — HIDAYAT: DIZAYN KONSEPSIYASI

**Holat:** Taklif — tasdiqlash kutilmoqda

---

## 1. KONSEPSIYA NOMI: "NUR VA GEOMETRIYA"

HIDAYAT dizayni ikki tamoyil ustiga quriladi:

**1. NUR (Yorug'lik)** — Premium sifat ekranda *yorug'lik* orqali ifodalanadi:
yumshoq chuqurlik, nafis soyalar, 3D ikonkalardagi yagona yorug'lik manbai.
Bezak emas — material sifati.

**2. GEOMETRIYA** — Islomiy estetika figurali tasvir orqali emas, balki
**geometrik tartib** orqali ifodalanadi: aniq ritm, simmetriya, proporsiya,
girih/arabesk naqshlarning juda past kontrastli izi.

### Nega aynan shu yondashuv

Islomiy san'at tarixan uch vositaga tayanadi: **geometriya, xattotlik va
islimiy (arabesk) naqsh**. Bu uchalasi ham zamonaviy raqamli interfeys
tiliga to'g'ridan-to'g'ri o'tkaziladi:

| Islomiy san'at vositasi | Interfeysdagi ifodasi |
|---|---|
| Geometrik naqsh (girih) | Grid tizimi, 8pt ritm, simmetrik kartalar |
| Xattotlik (xat) | Arabcha tipografiya iyerarxiyasi, oyat ko'rinishi |
| Islimiy naqsh | Juda past opacity'dagi fon tekstura, ajratuvchi elementlar |
| Muqarnas (chuqurlik) | Elevation tizimi, 3D ikonka chuqurligi |

---

## 2. DIZAYN TAMOYILLARI (6 TA)

### T1. Sokinlik (Calm)
Ilova ibodat va zikr konteksti uchun. Interfeys e'tiborni **o'ziga emas,
mazmunga** qaratadi.
- Bir ekranda bitta asosiy harakat
- Tajovuzkor rang, miltillovchi animatsiya, ortiqcha badge yo'q
- Bo'sh joy (white space) — hashamat belgisi

### T2. Hurmat (Reverence)
Diniy matn interfeys elementi emas — **markaziy qadriyat**.
- Qur'on matni hech qachon kichik, siqilgan yoki past kontrastli bo'lmaydi
- Arabcha matn ustiga hech qachon tugma/overlay qo'yilmaydi
- Diniy matn ustidan dekorativ effekt o'tkazilmaydi

### T3. Aniqlik (Clarity)
Namoz vaqti, qibla yo'nalishi, sana — bular **aniq ma'lumot**.
- Eng muhim raqam ekranda eng katta element
- Taxminiylik har doim ochiq ko'rsatiladi (masalan, kompas aniqligi)

### T4. Yagona til (Consistency)
10 ta modul — bitta ilova. Bir xil karta, bir xil sarlavha, bir xil ritm.

### T5. Hamma uchun (Accessible)
Katta shrift, yuqori kontrast, katta teginish maydoni — qo'shimcha emas,
asos. Foydalanuvchilar orasida keksa avlod ulushi yuqori.

### T6. Internetsiz ishonch (Offline-first ko'rinishi)
Qur'on internetsiz o'qiladi. Interfeys hech qachon "yuklanmoqda" holatida
osilib qolmaydi; keshlangan ma'lumot darhol ko'rsatiladi.

---

## 3. VIZUAL YO'NALISH: "PREMIUM" NIMANI ANGLATADI

Premium = **qimmat ko'rinish emas, puxta ishlanganlik.**

| Premium BELGISI (qo'llaniladi) | ANTI-PREMIUM (qo'llanilmaydi) |
|---|---|
| Chuqur, to'yingan asosiy rang | Och, "yuvilgan" yashil |
| Nozik, ko'p qatlamli soya | Qattiq qora soya |
| Yagona yorug'lik manbai (3D ikonka) | Har xil yo'nalishdagi soyalar |
| Optik tekislangan tipografika | Tasodifiy shrift o'lchamlari |
| Cheklangan rang palitrasi (60-30-10) | Kamalak ranglar |
| Oltin — faqat urg'u (≤10%) | Hamma joyda oltin gradient |
| Haqiqiy chuqurlik | Glassmorphism / blur ortiqchaligi |
| Mazmunli bo'sh joy | Siqilgan, to'ldirilgan ekran |

### Qat'iy taqiqlar (dizayn darajasida)
1. **Jonli mavjudot tasviri yo'q** — odam/hayvon surati, illyustratsiyasi yo'q.
2. **Ka'ba, masjid fotosurati bosh ekranda fon sifatida ishlatilmaydi** —
   geometrik abstraksiya ishlatiladi (bu diniy nizodan xoli yechim).
3. **Qur'on matni ustida gradient/soya yo'q.**
4. Emoji diniy kontekstda ishlatilmaydi.

---

## 4. RANG KONSEPSIYASI: "ISLAMIC GREEN"

Tasdiqlangan: **Islamic Green** — asosiy rang.

Talqin: **chuqur zumrad-yashil** (deep emerald), och o't-yashil emas.
Sabab: chuqur yashil premium va sokin; och yashil "болалар ilovasi" taassurotini beradi.

Rang taqsimoti **60–30–10** qoidasi bo'yicha:
- **60%** — neytral yuza (oq / juda och yashil-kulrang, dark'da chuqur yashil-qora)
- **30%** — asosiy yashil (sarlavha, tugma, faol holat)
- **10%** — oltin urg'u (faqat muhim urg'u: oyat raqami, premium detal)

Aniq HEX qiymatlari `02-design-system.md` da — **uchta variant** bilan.

---

## 5. 3D IKONKA KONSEPSIYASI

Tasdiqlangan: **Professional 3D UI Icons**.

Yagona uslub qoidasi: barcha 10 modul ikonkasi **bitta sahnada**
yaratilgandek ko'rinishi shart:
- Yagona yorug'lik manbai: **yuqori-chap, 135°**
- Yagona material: yarim-mat (semi-matte), metall yaltirashsiz
- Yagona perspektiva: izometrik-yaqin, bir xil kamera burchagi
- Yagona rang oilasi: yashil + oltin urg'u

Batafsil: `07-3d-ikonka-tizimi.md`

---

## 6. KONSEPSIYANING MODULLARGA TATBIQI

| Modul | Konsepsiyadagi asosiy g'oya |
|---|---|
| Bosh sahifa | "Hozir nima muhim" — keyingi namoz markazda |
| Namoz vaqtlari | Vaqt — eng katta raqam; qolgan hammasi ikkilamchi |
| Qibla kompas | Aniqlik va halollik: aniqlik darajasi ochiq ko'rsatiladi |
| Zikr tasbeh | Bitta katta harakat maydoni, minimal chalg'ituvchi element |
| Islomiy kalendar | Ikki sana tizimi teng hurmatda |
| Asmaul Husna | Xattotlik markazda, karta — ramka |
| Qur'on | Matn uchun maksimal joy, interfeys yo'qoladi |
| Duolar | O'qish qulayligi — uzun matn uchun optimallashtirilgan |
| Namoz o'rgatish | Qadamba-qadam, adashtirmaydigan ketma-ketlik |
| Tahorat o'rgatish | Xuddi shu ta'lim namunasi — yagona til |
