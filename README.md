# HIDAYAT

**HIDAYAT V1.0** — Islamic Premium mobil ilova.

> **Holat:** 1-bosqich (dizayn) — **taklif**, tasdiqlash kutilmoqda.
> Dasturlash va funksional implementatsiya hali boshlanmagan.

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

Bu repozitoriyda **diniy matn yo'q** (Qur'on oyatlari, duolar, zikrlar, Allohning ismlari, fiqhiy mazmun). Prototipdagi barcha diniy kontent joy egallovchi. Manbalar tasdiqlanmaguncha kiritilmaydi.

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
