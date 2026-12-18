# HIDAYAT

**HIDAYAT V1.0** — Islamic Premium mobil ilova.

> **Holat:** barcha 10 modul Flutter'da amalga oshirilgan, 246 ta test o'tadi.
> Diniy kontent (Asmaul Husna, namoz/tahorat) ulamo tekshiruvini kutmoqda.

## Modullar (V1.0)

1. Bosh sahifa
2. Namoz vaqtlari
3. Qibla kompas
4. Zikr tasbeh
5. Islomiy kalendar
6. Asmaul Husna
7. Qur'on (114 sura, arabcha matn, sura/oyat/juz navigatsiyasi, oxirgi o'qilgan joy, xatcho'plar, internetsiz o'qish — audio va tarjimasiz)
8. Duolar
9. Namoz o'rgatish
10. Tahorat o'rgatish

## Dizayn

Barcha hujjatlar va prototip `design/` papkasida:

| Fayl | Mazmun |
|---|---|
| `design/00-INDEX.md` | Umumiy indeks va tasdiqlangan talablar |
| `design/01-dizayn-konsepsiyasi.md` | Dizayn konsepsiyasi |
| `design/02-design-system.md` | Design System |
| `design/03-ux-tuzilma.md` | 10 modulning UX tuzilmasi |
| `design/04-navigatsiya-xaritasi.md` | Navigatsiya xaritasi |
| `design/05-ekran-holatlari.md` | Loading / empty / error / success |
| `design/06-arabcha-tipografiya.md` | Arabcha tipografiya |
| `design/07-3d-ikonka-tizimi.md` | 3D ikonka tizimi |
| `design/08-responsive.md` | Responsive dizayn |
| `design/09-accessibility.md` | Accessibility (WCAG 2.2) |
| `design/10-MANBALAR-TASDIQ-UCHUN.md` | **Diniy manbalar — tasdiq kutilmoqda** |
| `design/11-ochiq-savollar.md` | Qaror kutayotgan savollar |
| `design/tokens/design-tokens.json` | Dizayn tokenlari |
| `design/prototype/index.html` | Interaktiv prototip (brauzerda oching) |
| `design/prototype/icons.svg` | 11 ta rangli ikonka |

## Muhim

Qur'on arabcha matni va lotincha o'qilishi Açık Kuran ma'lumotlaridan olingan (foydalanuvchi qarori). Qolgan diniy kontent manbalar tasdiqlangandan keyin kiritiladi; 'Kontent manbalari' bo'limiga qarang.

## Flutter loyiha (V1.0 poydevori)

Repo ildizi — Flutter loyiha (Android + iOS).

```
flutter pub get
flutter run
flutter analyze && flutter test
```

- `lib/core/` — tema (dizayn tokenlari), umumiy vidjetlar, modul ro'yxati
- `lib/shell/` — 5 tabli asosiy qobiq (tab taqsimoti tasdiqlanishi kutilmoqda)
- `lib/features/` — 10 modul; hozircha faqat bo'sh holat (placeholder). Diniy kontent
  (Qur'on, duo, zikr, Asmaul Husna, fiqh) manbalar tasdiqlanmaguncha **qo'shilmagan**.
- `design/` — 1-bosqich dizayn hujjatlari va prototip

Telefon/bulutda qilingan o'zgarishlarni PC ga olish: `git pull` (branch: `claude/focused-faraday-mnca57`).

## Ishga tushirish

```
flutter pub get
flutter run -d chrome        # yoki Android qurilma/emulyator
flutter build apk --release  # build/app/outputs/flutter-apk/app-release.apk
flutter test
```

## Kontent manbalari

- Qur'on matni (114 sura, 6236 oyat) va juz chegaralari: Açık Kuran (mcp.acikkuran.com),
  `assets/data/quran.json`, `assets/data/juz.json` — ilova ichida, internetsiz ishlaydi.
- Lotincha o'qilishi (transcription): Açık Kuran, `assets/data/quran_translit.json` (6236 oyat). Tarjima (meal) ishlatilmaydi.
- Duolar: faqat Qur'ondagi duolar (arabcha matn Qur'on ma'lumotidan sura:oyat bo'yicha olinadi).
- **Ulamo tekshiruvi kutilmoqda:** Asmaul Husna ma'nolari, namoz va tahorat yo'riqnomalari.

## Namoz vaqtlari: dunyo bo'ylab

- Joy: GPS (vaqt zonasi va mamlakat avtomatik) yoki dunyodagi istalgan shaharni qidirish
  (Open-Meteo geokodlash). Vaqt zonasi IANA bazasidan: yozgi/qishki vaqt avtomatik.
- Usul mamlakat bo'yicha avtomatik (`lib/core/services/prayer_rules.dart`): Turkiya = Diyonat
  (Aladhan method 13 bilan Ankara uchun daqiqasigacha mos), Saudiya = Umm al-Qura va h.k.
  Qo'lda o'zgartirish va har bir vaqtga daqiqa tuzatish mumkin.
- Bildirishnoma: vaqt kirganda ovozli xabar + oldindan eslatma (0-60 daqiqa). Android'da aniq
  signal (`SCHEDULE_EXACT_ALARM`) va telefon qayta yoqilganda tiklash. Ro'yxat ilova ochilganda
  yangilanadi (keyingi ~6 kun oldindan rejalashtiriladi).
- Azon ovozi: `android/app/src/main/res/raw/adhan.mp3` — "The Adhan" (Aaqib Azeez), Wikimedia
  Commons, **CC0**; manba `android/app/ADHAN-SOURCE.txt`. Faqat namoz vaqti kirganda; oldindan
  eslatmada qisqa odatiy ovoz. (iOS uchun alohida ≤30 soniyalik fayl kerak, hali qo'shilmagan.)
