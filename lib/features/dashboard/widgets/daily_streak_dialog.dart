import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/daily_habit_slot.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

export '../../../core/models/daily_habit_slot.dart';

class DailyStreakDialog extends StatelessWidget {
  static const String kLastDailyCheckInDateKey = 'last_daily_checkin_date';

  final int streakDays;
  final List<DailyHabitSlot>? weeklySlots;

  const DailyStreakDialog({
    super.key,
    required this.streakDays,
    this.weeklySlots,
  });

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<void> show({
    required BuildContext context,
    required int streakDays,
    List<DailyHabitSlot>? weeklySlots,
    bool forceShowForTesting = false,
  }) async {
    if (!forceShowForTesting) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final todayStr = formatDate(DateTime.now());
        final lastDate = prefs.getString(kLastDailyCheckInDateKey);
        if (lastDate == todayStr) {
          return;
        }
      } catch (_) {}
    }

    if (!context.mounted) return;

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Daily Streak Dialog',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, anim1, anim2) => DailyStreakDialog(
        streakDays: streakDays,
        weeklySlots: weeklySlots,
      ),
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.08),
              end: Offset.zero,
            ).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );
  }

  List<DailyHabitSlot> _effectiveSlots() {
    if (weeklySlots != null && weeklySlots!.length == 7) {
      return weeklySlots!;
    }
    final todayWeekday = DateTime.now().weekday;
    const dayKeys = [
      'day_mon',
      'day_tue',
      'day_wed',
      'day_thu',
      'day_fri',
      'day_sat',
      'day_sun',
    ];
    const defaultAbbrs = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return List<DailyHabitSlot>.generate(7, (index) {
      final wd = index + 1;
      return DailyHabitSlot(
        weekday: wd,
        dayKey: dayKeys[index],
        defaultAbbr: defaultAbbrs[index],
        hours: 0.0,
        displayHours: '--',
        isCompleted: false,
        isToday: wd == todayWeekday,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final slots = _effectiveSlots();
    const rotations = [-0.05, 0.04, -0.03, 0.05, -0.04, 0.03, -0.02];

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest, // #FFFFFF cardstock
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2B2421), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF2B2421),
                offset: Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Airmail Border
              SizedBox(
                height: 7,
                width: double.infinity,
                child: CustomPaint(
                  painter: _AirmailBorderPainter(),
                ),
              ),

              // Content Body with Compact Mobile-First Spacing
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Row: Brass Seal + rubber wax postmark
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.mark_email_read_outlined,
                              size: 16,
                              color: Color(0xFF994703),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              loc.translate('streak_dialog_checkin'),
                              style: AppTypography.courierPrime(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: const Color(0xFF727971),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFC1C8C0), width: 1.0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified,
                                size: 12,
                                color: Color(0xFF2E5339),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                loc.translate('streak_dialog_team'),
                                style: AppTypography.courierPrime(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2E5339),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Greeting
                    Text(
                      loc.translate('streak_dialog_title'),
                      style: AppTypography.literata(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF211A17),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loc
                          .translate('streak_dialog_body')
                          .replaceAll('{days}', '$streakDays'),
                      style: AppTypography.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF424842),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Punch-Card Habit Row (MON-SUN)
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFEDE0DB), width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                loc.translate('streak_dialog_this_week'),
                                style: AppTypography.courierPrime(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: const Color(0xFF727971),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFDBC9),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: const Color(0xFFFC934F), width: 0.8),
                                ),
                                child: Text(
                                  loc.translate('streak_dialog_xp_boost'),
                                  style: AppTypography.courierPrime(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF994703),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (int i = 0; i < slots.length; i++) ...[
                                if (i > 0) const SizedBox(width: 4),
                                _buildDaySlot(
                                  day: loc.translate(slots[i].dayKey),
                                  isCompleted: slots[i].isCompleted,
                                  isToday: slots[i].isToday,
                                  isPending: !slots[i].isCompleted && !slots[i].isToday,
                                  hours: slots[i].isCompleted
                                      ? slots[i].displayHours
                                      : (slots[i].isToday
                                          ? loc.translate('streak_dialog_today')
                                          : slots[i].displayHours),
                                  rotation: rotations[i % rotations.length],
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Action Push Button
                    GestureDetector(
                      onTap: () async {
                        Navigator.of(context).pop();
                        try {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString(
                            kLastDailyCheckInDateKey,
                            formatDate(DateTime.now()),
                          );
                        } catch (_) {}
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E5339),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF2B2421), width: 1.2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF2B2421),
                              offset: Offset(0, 3),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          loc.translate('streak_dialog_cta'),
                          style: AppTypography.literata(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDaySlot({
    required String day,
    bool isCompleted = false,
    bool isToday = false,
    bool isPending = false,
    required String hours,
    double rotation = 0.0,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            day,
            style: AppTypography.courierPrime(
              fontSize: 9,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
              color: isToday ? const Color(0xFF994703) : const Color(0xFF727971),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday
                  ? const Color(0xFFFFDBC9)
                  : (isCompleted ? Colors.white : Colors.transparent),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isToday
                    ? const Color(0xFFFC934F)
                    : (isCompleted
                        ? const Color(0xFFC1C8C0)
                        : const Color(0xFFEDE0DB)),
                width: isToday ? 1.2 : 0.8,
              ),
            ),
            child: isCompleted
                ? Transform.rotate(
                    angle: rotation,
                    child: Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: isToday ? const Color(0xFF994703) : const Color(0xFF2E5339),
                    ),
                  )
                : (isToday
                    ? const Icon(
                        Icons.local_fire_department,
                        size: 16,
                        color: Color(0xFF994703),
                      )
                    : Text(
                        '--',
                        style: AppTypography.courierPrime(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFC1C8C0),
                        ),
                      )),
          ),
          const SizedBox(height: 3),
          Text(
            hours,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.courierPrime(
              fontSize: 8,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
              color: isToday
                  ? const Color(0xFF994703)
                  : (isCompleted ? const Color(0xFF2E5339) : const Color(0xFFC1C8C0)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Repeating 45-degree airmail diagonal stripes painter
/// Rust (#994703), Ivory (#FFF8F6), Navy (#223261), Ivory (#FFF8F6)
class _AirmailBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));

    const stripeWidth = 10.0;
    final colors = [
      const Color(0xFF994703), // Rust
      const Color(0xFFFFF8F6), // Ivory
      const Color(0xFF223261), // Navy
      const Color(0xFFFFF8F6), // Ivory
    ];

    final paint = Paint()..style = PaintingStyle.fill;

    // Project coordinates onto a 45-degree angle
    final diagonalLength = size.width + size.height * 2;

    int colorIndex = 0;
    for (double x = -size.height; x < diagonalLength; x += stripeWidth) {
      paint.color = colors[colorIndex % colors.length];

      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + stripeWidth, size.height)
        ..lineTo(x + stripeWidth + size.height, 0)
        ..lineTo(x + size.height, 0)
        ..close();

      canvas.drawPath(path, paint);
      colorIndex++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
