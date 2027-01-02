import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/core/widgets/emoji_text.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('a string without a mapped emoji renders as plain Text', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const EmojiText('Good evening')));

    expect(find.text('Good evening'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a mapped emoji renders as 3D artwork inline', (tester) async {
    await tester.pumpWidget(
      wrap(const EmojiText('Good evening 🌙', style: TextStyle(fontSize: 20))),
    );

    expect(find.byType(Image), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, closeTo(24, 0.01)); // 20px text × 1.2
  });

  testWidgets('an unmapped emoji stays as text', (tester) async {
    await tester.pumpWidget(wrap(const EmojiText('Ramadan 🎯')));

    expect(find.byType(Image), findsNothing);
    expect(find.textContaining('🎯'), findsOneWidget);
  });
}
