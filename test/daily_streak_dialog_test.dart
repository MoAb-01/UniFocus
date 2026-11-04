import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unifocus/features/dashboard/widgets/daily_streak_dialog.dart';

void main() {
  testWidgets('DailyStreakDialog renders within mobile bounds and dismisses cleanly', (tester) async {
    // Configure standard mobile screen size (390 x 844)
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  DailyStreakDialog.show(context: context, streakDays: 14);
                },
                child: const Text('Show Dialog'),
              );
            },
          ),
        ),
      ),
    );

    // Open Dialog
    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();

    // Verify key elements from spec
    expect(find.text('DAILY CHECK-IN'), findsOneWidget);
    expect(find.text('THE TEAM'), findsOneWidget);
    expect(find.text("You're Rockin It !"), findsOneWidget);
    expect(
      find.text("You've logged in 14 days in a row. Keep the momentum going for today's classes and homework."),
      findsOneWidget,
    );
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('+15% XP BOOST'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('DAILY NOTE'), findsOneWidget);
    expect(find.text('“The first way to eat an elephant, is bite by bite :)”'), findsOneWidget);
    expect(find.text("Let's Study"), findsOneWidget);

    // Tap CTA to close
    await tester.tap(find.text("Let's Study"));
    await tester.pumpAndSettle();

    // Verify dismissed
    expect(find.text("You're Rockin It !"), findsNothing);
  });
}
