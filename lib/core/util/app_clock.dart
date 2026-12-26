/// Ilovaning yagona soati. Testlarda (ekran tasvirlari) vaqtni qotirish uchun
/// [override] beriladi; ilovaning o'zida har doim haqiqiy vaqt ishlaydi.
abstract final class AppClock {
  static DateTime Function()? override;
  static DateTime now() => (override ?? DateTime.now)();
}
