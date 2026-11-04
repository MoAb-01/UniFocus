import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class DailyStreakDialog extends StatelessWidget {
  final int streakDays;

  const DailyStreakDialog({
    super.key,
    required this.streakDays,
  });

  static Future<void> show({
    required BuildContext context,
    required int streakDays,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Daily Streak Dialog',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (ctx, anim1, anim2) => DailyStreakDialog(streakDays: streakDays),
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 0.2),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: FadeTransition(opacity: anim, child: child),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                              'DAILY CHECK-IN',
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
                                'THE TEAM',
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
                      "You're Rockin It !",
                      style: AppTypography.literata(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF211A17),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "You've logged in $streakDays days in a row. Keep the momentum going for today's classes and homework.",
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
                                'THIS WEEK',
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
                                  '+15% XP BOOST',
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
                              _buildDaySlot(
                                day: 'MON',
                                isCompleted: true,
                                hours: '3.2h',
                                rotation: -0.05,
                              ),
                              const SizedBox(width: 4),
                              _buildDaySlot(
                                day: 'TUE',
                                isCompleted: true,
                                hours: '4.0h',
                                rotation: 0.04,
                              ),
                              const SizedBox(width: 4),
                              _buildDaySlot(
                                day: 'WED',
                                isCompleted: true,
                                hours: '2.5h',
                                rotation: -0.03,
                              ),
                              const SizedBox(width: 4),
                              _buildDaySlot(
                                day: 'THU',
                                isCompleted: true,
                                hours: '3.8h',
                                rotation: 0.05,
                              ),
                              const SizedBox(width: 4),
                              _buildDaySlot(
                                day: 'FRI',
                                isToday: true,
                                hours: 'TODAY',
                              ),
                              const SizedBox(width: 4),
                              _buildDaySlot(
                                day: 'SAT',
                                isPending: true,
                                hours: '--',
                              ),
                              const SizedBox(width: 4),
                              _buildDaySlot(
                                day: 'SUN',
                                isPending: true,
                                hours: '--',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Tear-Off Memo Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2B2421), width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.push_pin,
                                size: 12,
                                color: Color(0xFF994703),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'DAILY NOTE',
                                style: AppTypography.courierPrime(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: const Color(0xFF994703),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '“The first way to eat an elephant, is bite by bite :)”',
                            style: AppTypography.literata(
                              fontSize: 12.5,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF211A17),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Action Push Button
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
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
                          "Let's Study",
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
            child: isToday
                ? const Icon(
                    Icons.local_fire_department,
                    size: 16,
                    color: Color(0xFF994703),
                  )
                : (isCompleted
                    ? Transform.rotate(
                        angle: rotation,
                        child: const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Color(0xFF2E5339),
                        ),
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
