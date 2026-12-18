import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/features/tasbeh/tasbeh_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('sanash, maqsad va nolga qaytarish', () async {
    SharedPreferences.setMockInitialValues({});
    final c = TasbehController(await SharedPreferences.getInstance());
    await c.setTarget(2);
    await c.increment();
    expect(c.count, 1);
    expect(c.reachedTarget, false);
    await c.increment();
    expect(c.reachedTarget, true);
    expect(c.today, 2);
    await c.reset();
    expect(c.count, 0);
    expect(c.today, 2);
  });

  test('saqlangan qiymat qayta yuklanadi', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    await TasbehController(p).increment();
    expect(TasbehController(p).count, 1);
  });
}
