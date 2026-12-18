# 06 — ARABCHA TIPOGRAFIYA TIZIMI

**Holat:** Taklif — shrift tanlovi tasdiqlash kutilmoqda

---

## 1. MUAMMONING MOHIYATI

Arabcha matn lotin matnidan **tubdan farq qiladi**:

| Xususiyat | Lotin | Arab |
|---|---|---|
| Yo'nalish | LTR | **RTL** |
| Harflar bog'lanishi | Alohida | **Bog'lanadi** (4 shakl: boshlang'ich/o'rta/oxirgi/alohida) |
| Diakritik belgilar | Kam | **Ko'p** (harakat/tashkil: fatha, kasra, damma, sukun, shadda…) |
| Vertikal joy talabi | Standart | **Ancha ko'p** (belgilar yuqori va pastga chiqadi) |
| Letter-spacing | Mumkin | **MUTLAQO MUMKIN EMAS** (bog'lanish buziladi) |
| Optik o'lcham | — | Bir xil px'da lotin'dan **kichikroq ko'rinadi** |

**Eng katta xato:** arabcha matnni lotin tipografiya qoidalari bilan
joylashtirish. Natija: harakat belgilari kesiladi, qatorlar ustma-ust tushadi.

---

## 2. SHRIFT TANLOVI — VARIANTLAR (tasdiq kerak)

### 2.1 Qur'on matni uchun

| Variant | Shrift | Uslub | Izoh |
|---|---|---|---|
| **A (tavsiya)** | **KFGQPC Uthmanic Script HAFS** | Usmoniy xat | Qur'on nashri uchun maxsus; King Fahd Complex chiqargan. **Litsenziya shartlarini tasdiqlash kerak** |
| B | **Amiri Quran** | Nasx (Bulaq uslubi) | SIL OFL — ochiq litsenziya, Qur'on uchun maxsus variant |
| C | **Scheherazade New** | Nasx | SIL OFL, SIL International. Juda keng Unicode qamrovi |

> **MUHIM:** Qur'on matni uchun shrift **oddiy arab shrifti bo'lmasligi** kerak.
> Usmoniy imlo (rasm al-usmoniy) maxsus belgilarga ega (masalan, kichik alif,
> maxsus to'xtash belgilari). Oddiy shrift bu belgilarni noto'g'ri ko'rsatadi
> yoki umuman ko'rsatmaydi.

> ⚠️ **Litsenziya masalasi:** Variant A tijoriy ilovada ishlatish uchun
> litsenziya tekshiruvini talab qiladi. Variant B va C ochiq litsenziyali
> (SIL OFL) va xavfsiz. **Bu qaror sizniki** — `11-ochiq-savollar.md`.

### 2.2 Duo va Asmaul Husna uchun

| Variant | Shrift | Izoh |
|---|---|---|
| **A (tavsiya)** | **Amiri** | Klassik nasx, nafis, premium his |
| B | **Scheherazade New** | O'qilishi qulayroq, kamroq bezakli |
| C | **Noto Naskh Arabic** | Eng neytral, ekran uchun optimal |

### 2.3 Interfeys ichidagi qisqa arabcha (namoz nomlari)

**Tavsiya: Noto Naskh Arabic** yoki **IBM Plex Sans Arabic** —
interfeys elementi sifatida neytral ko'rinadi.

---

## 3. ARABCHA TIPOGRAFIK SHKALA

| Token | Size | Line-height | Nisbat | Qo'llanishi |
|---|---|---|---|---|
| `ar-ayah-sm` | 26px | 55px | **2.1** | Qur'on, kichik rejim |
| `ar-ayah` | 30px | 63px | **2.1** | Qur'on, standart |
| `ar-ayah-lg` | 34px | 71px | **2.1** | Qur'on, katta |
| `ar-ayah-xl` | 40px | 84px | **2.1** | Qur'on, juda katta |
| `ar-name` | 38px | 68px | **1.8** | Asmaul Husna ismi |
| `ar-dua` | 26px | 52px | **2.0** | Duo matni |
| `ar-inline` | 22px | 42px | **1.9** | Matn ichidagi qisqa arabcha |
| `ar-label` | 18px | 32px | **1.8** | Namoz nomi (الفجر) |

### Qat'iy qoidalar
1. **Line-height hech qachon 1.8 dan past emas.** Harakat belgilari kesiladi.
   Qur'on matni uchun **2.1** — chunki usmoniy imloda belgilar eng ko'p.
2. **`letter-spacing: 0` — har doim.** Hech qanday holatda o'zgartirilmaydi.
   (Bu WCAG SC 1.4.12 ning rasmiy istisnosiga ham to'g'ri keladi.)
3. **`word-spacing` o'zgartirilmaydi** — arab yozuvida so'z chegarasi
   bog'lanish bilan belgilanadi.
4. Arabcha matn **hech qachon `text-transform`** olmaydi (ma'nosiz).
5. Arabcha matn **hech qachon italic/oblique** qilinmaydi (xat buziladi).
6. **Sintetik bold ishlatilmaydi** — shriftning haqiqiy bold varianti bo'lsagina.
7. Arabcha matn o'lchami lotinga nisbatan **~1.3× katta** bo'ladi (optik tenglik).

---

## 4. YO'NALISH (RTL) QOIDALARI

| Element | Qoida |
|---|---|
| Arabcha matn bloki | `direction: rtl`, `text-align: right` (yoki justify) |
| Oyat raqami | Oyat **oxirida** (ya'ni chapda), arab-hind raqami bilan: ٱ١ ٢ ٣ |
| Interfeys (o'zbekcha) | LTR qoladi — ilova tili o'zbekcha |
| Aralash blok | Arabcha blok alohida konteynerда, `lang="ar" dir="rtl"` |
| Scroll yo'nalishi | Vertikal (o'zgarmaydi) |

> **Qaror kerak:** Butun interfeys RTL ga o'tishi kerakmi (agar kelajakda
> arab tili qo'shilsa)? V1.0 da interfeys faqat o'zbekcha deb qabul qildim.
> `11-ochiq-savollar.md`

---

## 5. QUR'ON MATNI KO'RINISHI — IKKI REJIM

### 5.1 Mushaf rejimi (sahifa ko'rinishi)
- Oyatlar **ketma-ket** oqadi, bosma mushaf kabi
- Oyat oxirida dumaloq oyat belgisi ۝ ichida raqam
- Justify (ikki tomonga tekislash)
- **Ustunlik:** an'anaviy, tanish ko'rinish
- **Kamchiligi:** aniq oyatga murojaat qilish qiyinroq

### 5.2 Oyat rejimi (ro'yxat ko'rinishi) — **tavsiya: standart**
- Har bir oyat **alohida blok**
- Oyat raqami chap tomonda, dumaloq belgida
- Oyatlar orasida `space-6` (24px) oraliq
- Nozik ajratuvchi chiziq (`border-dec`)
- **Ustunlik:** xatcho'p qo'yish, nusxalash, ulashish oson; o'qish aniqroq
- **Kamchiligi:** sahifada kamroq matn sig'adi

> Foydalanuvchi sozlamalarda ikkalasini almashtira oladi.

---

## 6. O'QISH SOZLAMALARI (Qur'on moduli)

Foydalanuvchi boshqara oladigan parametrlar:

| Parametr | Variantlar | Standart |
|---|---|---|
| Arabcha shrift o'lchami | 26 / 30 / 34 / 40px | 30px |
| Ko'rinish rejimi | Mushaf / Oyat | Oyat |
| Fon rejimi | Oq / Sepia / Tungi | **Sepia** |
| Harakat (tashkil) ko'rsatish | Yoqilgan / O'chirilgan | Yoqilgan |
| Ekranni o'chirmaslik | Yoqilgan / O'chirilgan | O'chirilgan |

> ⚠️ "Harakatni o'chirish" — bu **matnni o'zgartirish emas**, faqat
> ko'rsatishni boshqarish. Asl matn o'zgarmaydi.

---

## 7. TIPOGRAFIK NAMUNA (specimen)

Prototipda arabcha tipografiya namunasi uchun **Basmala** ishlatilgan:

> بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ

**MUHIM OGOHLANTIRISH:** Bu namuna **faqat tipografik ko'rinishni
(line-height, harakat belgilari joylashuvi, shrift sifatini) ko'rsatish
uchun** keltirildi. Yakuniy ilovaga kiradigan **har bir harf va harakat
tasdiqlangan mushaf manbasidan** olinishi shart —
`10-MANBALAR-TASDIQ-UCHUN.md` ga qarang.

Prototipdagi boshqa barcha arabcha "matn" — **joy egallovchi (placeholder)**,
diniy mazmun emas, va u yerda shunday belgilangan.

---

## 8. TEXNIK TALABLAR (dizayndan kelib chiqadigan)

1. Shrift **ilova ichiga joylashtirilади** (bundled) — internetsiz ishlashi shart.
2. Shrift fayli hajmi: arabcha shriftlar katta (~500KB–2MB). Faqat kerakli
   belgilar bilan subset qilinadi (Qur'on uchun to'liq subset shart).
3. **Font fallback zanjiri** aniqlanishi kerak — agar asosiy shrift
   yuklanmasa, usmoniy belgilar yo'qolmasligi uchun.
4. Harakat belgilari uchun **clipping tekshiruvi** majburiy test holati.
