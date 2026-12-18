# Qur'on manbasi hisoboti: Açık Kuran MCP (tasdiq uchun)

Foydalanuvchi ko'rsatgan manba: `https://mcp.acikkuran.com` (acikkuran.com / quran.so ma'lumotlari).
**Qaror (foydalanuvchi):** Açık Kurandan faqat arabcha yozuv va lotincha o'qilishi olinadi; tarjima olinmaydi.
**Holat:** arabcha matn va `quran_translit.json` ilovada. Quyidagi nashr/litsenziya savollari ochiq qoladi.

## Tekshiruv natijasi (men ko'rganlarim)
- Yuklandi: 114 sura, 6236 oyat; har bir suradagi oyat soni `list_surahs` bilan mos; bo'sh oyat yo'q.
- Server o'zini "Qur'on matni, transkripsiya, tarjimalar..." ma'lumoti deb ataydi. **Arab matni qaysi nashr/mushafdan olingani, muallif va litsenziya hech qayerda yozilmagan** (sayt: "ochiq manbali loyiha", API hujjatida ham yo'q).
- Imlo Madina Mushafidan farq qiladi (turk nashri uslubi): masalan `أَحَد` o'rniga `اَحَدٌ` (hamzasiz alif), `الرَّحِيمِ` o'rniga `الرَّح۪يمِ` (U+06EA), oyat oxiri belgilari yo'q.
- Matnda texnik belgilar bor: NBSP (135), ZWNJ (15), tatweel (944), tor NBSP (9).
- `page` maydoni Fotiha uchun 0 — mushaf sahifa raqamlari qaysi nashrga tegishli ekani noma'lum.
- REST API kalit talab qiladi va mobil ilovadan to'g'ridan-to'g'ri chaqirishga ruxsat bermaydi; MCP ochiq (120 so'rov/daqiqa).

## Qaror kerak
1. Shu imlo (turk nashri) V1.0 uchun yaroqlimi, yoki Madina Mushafi (Tanzil/King Fahd Complex) kerakmi?
2. Muallif/nashr va litsenziyani Açık Kuran dan yozma so'rab olishmi?
3. Texnik belgilarni (NBSP, ZWNJ, tatweel) o'zgartirmay saqlaymizmi?

Skript: `tools/quran/fetch_acikkuran.py`.
