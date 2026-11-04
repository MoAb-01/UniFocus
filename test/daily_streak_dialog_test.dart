import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unifocus/core/localization/app_localizations.dart';
import 'package:unifocus/core/models/study_session.dart';
import 'package:unifocus/core/services/academic_service.dart';
import 'package:unifocus/core/services/storage_service.dart';
import 'package:unifocus/features/dashboard/widgets/daily_streak_dialog.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTestApp({
    Locale locale = const Locale('en'),
    int streakDays = 14,
    List<DailyHabitSlot>? weeklySlots,
    bool forceShowForTesting = false,
  }) {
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
                DailyStreakDialog.show(
                  context: context,
                  streakDays: streakDays,
                  weeklySlots: weeklySlots,
                  forceShowForTesting: forceShowForTesting,
                );
              },
              child: const Text('Show Dialog'),
            );
          },
        ),
      ),
    );
  }

  testWidgets('DailyStreakDialog renders English copy, saves check-in date in SharedPreferences, and skips duplicate show on same day', (tester) async {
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

    // Tap CTA to close and persist check-in date
    await tester.tap(find.text("Yay Let's GOO!"));
    await tester.pumpAndSettle();

    // Verify dismissed
    expect(find.text("You're Rockin It !"), findsNothing);

    // Verify SharedPreferences recorded today's date
    final prefs = await SharedPreferences.getInstance();
    final todayStr = DailyStreakDialog.formatDate(DateTime.now());
    expect(prefs.getString(DailyStreakDialog.kLastDailyCheckInDateKey), todayStr);

    // Attempting to show again on same day without forceShowForTesting should do nothing
    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();
    expect(find.text("You're Rockin It !"), findsNothing);
  });

  testWidgets('Logging study time immediately updates the corresponding day punch slot', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final storage = StorageService();
    await storage.init();
    final academicService = AcademicService(storage);

    // Log 90 minutes (1.5h) of study time today
    await academicService.recordStudySessionAndReward(
      StudySession(
        id: 'test_session_1',
        courseId: 'cs101',
        courseCode: 'CS 101',
        taskTitle: 'Algorithms Practice',
        durationMinutes: 90,
        timestamp: DateTime.now(),
        completed: true,
      ),
    );

    final weeklySlots = academicService.getWeeklyStudySlots();
    final todaySlot = weeklySlots.firstWhere((s) => s.isToday);
    expect(todaySlot.isCompleted, isTrue);
    expect(todaySlot.displayHours, '1.5h');

    await tester.pumpWidget(
      buildTestApp(
        streakDays: academicService.profile.studyStreakDays,
        weeklySlots: weeklySlots,
        forceShowForTesting: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();

    // Verify 1.5h appears in the punch-card slot
    expect(find.text('1.5h'), findsOneWidget);
  });

  testWidgets('DailyStreakDialog renders Turkish with matching casual vibe', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(buildTestApp(locale: const Locale('tr'), forceShowForTesting: true));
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

    await tester.pumpWidget(buildTestApp(locale: const Locale('ar'), forceShowForTesting: true));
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
