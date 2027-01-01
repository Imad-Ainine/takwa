import 'package:flutter_test/flutter_test.dart';
import 'package:takwa_core/takwa_core.dart';

void main() {
  group('taqwaLevelFor', () {
    test('uses documented point thresholds', () {
      expect(taqwaLevelFor(0), TaqwaLevel.mubtadi);
      expect(taqwaLevelFor(99), TaqwaLevel.mubtadi);
      expect(taqwaLevelFor(100), TaqwaLevel.salik);
      expect(taqwaLevelFor(299), TaqwaLevel.salik);
      expect(taqwaLevelFor(300), TaqwaLevel.mujahid);
      expect(taqwaLevelFor(599), TaqwaLevel.mujahid);
      expect(taqwaLevelFor(600), TaqwaLevel.mutaqi);
      expect(taqwaLevelFor(10000), TaqwaLevel.mutaqi);
    });

    test('negative points resolve to mubtadi', () {
      expect(taqwaLevelFor(-50), TaqwaLevel.mubtadi);
    });
  });

  group('TaqwaLevel enum', () {
    test('has all levels in ascending order', () {
      const levels = TaqwaLevel.values;
      expect(levels, [
        TaqwaLevel.mubtadi,
        TaqwaLevel.salik,
        TaqwaLevel.mujahid,
        TaqwaLevel.mutaqi,
      ]);
    });
  });
}
