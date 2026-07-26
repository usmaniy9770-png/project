# Foundry Digital Manufacturing Platform

Quyish zavodi rahbariyatiga taqdimot qilish uchun yaratilgan interaktiv demo — SAP / Siemens Opcenter / Rockwell FactoryTalk darajasidagi premium korporativ ERP/MES interfeysi.

Bu ommaviy landing page emas — yopiq korporativ dastur. Birinchi ekran har doim **LOGIN** sahifasi, har bir bo'lim faqat o'ziga tegishli login/parol bilan kirib, faqat o'zi uchun mo'ljallangan dashboardni ko'radi.

## Ishga tushirish

```bash
npm install
npm run dev
```

Production build:

```bash
npm run build
npm run preview
```

## Kirish (login/parol)

Login sahifasidagi **"Demo: barcha rollar bilan tezkor kirish"** paneli orqali barcha 22 ta rol bilan bir bosishda kirish mumkin. Qo'lda kiritish uchun asosiy hisoblar:

| Rol | Login | Parol |
| --- | --- | --- |
| Direktor | `direktor` | `direktor2026` |
| Administrator | `admin` | `admin2026` |
| Ishlab chiqarish boshlig'i | `ishlabchiqarish` | `ishlab2026` |
| Qoliplash bo'limi | `qoliplash` | `qolip2026` |
| Eritish sexi | `eritish` | `eritish2026` |
| Quyish operatori | `quyish` | `quyish2026` |
| CNC bo'limi | `cnc` | `cnc2026` |
| Sifat nazorati | `sifat` | `sifat2026` |
| Ombor | `ombor` | `ombor2026` |

To'liq ro'yxat: `src/config/roles.ts` (22 ta rol — Administrator, Direktor, Ishlab chiqarish boshlig'i, Planlash, Texnolog, Konstruktor, Simulyatsiya muhandisi, Model sexi, 3D Sand Printing, Qoliplash, Eritish, Quyish, Tozalash, Issiqlik ishlovi, CNC, Frezalash, Sifat nazorati, Laboratoriya, CMM, Ombor, Xarid, Sotuv).

## Arxitektura

```
src/
  types.ts                 Barcha domain tiplar (Order, Recipe, Equipment, Inventory...)
  data/                     Namunaviy (mock) ma'lumotlar: buyurtmalar, retseptlar, uskunalar, ombor
  config/
    roles.ts                22 rol: login/parol/route/ikonka
    departments.ts           Har bir bo'lim uchun workflow bosqichi konfiguratsiyasi
  store/
    authStore.ts             Zustand — joriy foydalanuvchi (localStorage'da saqlanadi)
    factoryStore.ts          Zustand — buyurtmalar/uskunalar holati + workflow dvigateli
  components/
    layout/                  Sidebar, Topbar, AppShell
    ui/                       Card, StatCard, Badge, Button, Modal, ProgressBar...
    WorkflowPipeline.tsx      21 bosqichli pipeline vizualizatsiyasi
    OrdersTable.tsx           Qayta ishlatiladigan buyurtmalar jadvali
    CompleteStageAction.tsx   "Operatsiyani yakunlash" modali — workflow dvigateliga ulanadi
  pages/
    LoginPage.tsx
    DirectorDashboard.tsx     Direktor / Ishlab chiqarish boshlig'i uchun umumiy panel
    LiveFactoryDashboard.tsx  Katta ekran uchun real vaqt monitoring
    AdminDashboard.tsx
    RecipesPage.tsx
    AIAssistantPage.tsx
    GenericDepartmentPage.tsx Konfiguratsiya asosida ishlaydigan universal bo'lim paneli
    departments/              Individual maydonlar talab qilingan bo'limlar uchun maxsus panellar
                              (Qoliplash, Eritish, Quyish, Tozalash, CNC, Sifat nazorati, Ombor)
```

### Workflow dvigateli

Har bir buyurtma 21 bosqichdan iborat pipeline orqali o'tadi (`src/data/workflowStages.ts`):

Mijoz buyurtmasi → Texnik chizma → Muhandis tekshiruvi → Recipe → Ishlab chiqarish rejasi → Model tayyorlash → Simulyatsiya → 3D Qum Bosma → Qoliplash → Eritish → Quyish → Sovitish → Ajratish → Tozalash → Issiqlik ishlovi → CNC → O'lchash → Sifat nazorati → Tayyor mahsulot → Omborga qabul → Jo'natish.

Har bir bo'lim dashboardida **"Operatsiyani yakunlash"** tugmasi bosilganda (`factoryStore.completeStage`):
- operator va vaqt saqlanadi,
- xarajat retsept asosida hisoblanadi va buyurtma umumiy xarajatiga qo'shiladi,
- buyurtma avtomatik keyingi bosqichga (demak, keyingi bo'limga) o'tadi.

Direktor va Live Factory Dashboard barcha buyurtmalarning joriy bosqichini real vaqtda ko'radi.

## Texnologiyalar

React 19 + TypeScript + Vite + Tailwind CSS v4 + Zustand + React Router + Recharts + lucide-react.

## Eslatma

Barcha ma'lumotlar (buyurtmalar, retseptlar, uskunalar, ombor) demo/namoyish maqsadida yaratilgan mock ma'lumotlardir. Bu loyiha ishlab chiqarish (production) ERP tizimiga aylantirish uchun mo'ljallangan arxitektura bilan yozilgan — real backend/API bilan almashtirish uchun `src/store` va `src/data` qatlamlarini yangilash yetarli.
