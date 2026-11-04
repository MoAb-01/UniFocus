import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unifocus/core/localization/app_localizations.dart';
import 'package:unifocus/features/dashboard/widgets/daily_streak_dialog.dart';

void main() {
  Widget buildTestApp({Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
    );
  }

  testWidgets('DailyStreakDialog renders English with hype student copy & dismisses cleanly', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(buildTestApp(locale: const Locale('en')));
    await tester.pumpAndSettle();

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
    expect(find.text('DAILY NOTE'), findsNothing);
    expect(find.text("Yay Let's GOO!"), findsOneWidget);

    // Tap CTA to close
    await tester.tap(find.text("Yay Let's GOO!"));
    await tester.pumpAndSettle();

    // Verify dismissed
    expect(find.text("You're Rockin It !"), findsNothing);
  });

  testWidgets('DailyStreakDialog renders Turkish with matching casual vibe', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(buildTestApp(locale: const Locale('tr')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('GÜNLÜK YOKLAMA'), findsOneWidget);
    expect(find.text('EKİP'), findsOneWidget);
    expect(find.text('Ateş Ediyorsun! 🔥'), findsOneWidget);
    expect(find.text('BU HAFTA'), findsOneWidget);
    expect(find.text('+%15 XP BONUSU'), findsOneWidget);
    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.text('Aynen, Hadi Uçalım! 🚀'), findsOneWidget);

    await tester.tap(find.text('Aynen, Hadi Uçalım! 🚀'));
    await tester.pumpAndSettle();
    expect(find.text('Ateş Ediyorsun! 🔥'), findsNothing);
  });

  testWidgets('DailyStreakDialog renders Arabic with matching casual vibe', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(buildTestApp(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الحضور'), findsOneWidget);
    expect(find.text('الفريق'), findsOneWidget);
    expect(find.text('وحش والله! 🔥'), findsOneWidget);
    expect(find.text('هذا الأسبوع'), findsOneWidget);
    expect(find.text('+15% زيادة XP'), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('كفو، يلا ندعس! 🔥'), findsOneWidget);

    await tester.tap(find.text('كفو، يلا ندعس! 🔥'));
    await tester.pumpAndSettle();
    expect(find.text('وحش والله! 🔥'), findsNothing);
  });
}
