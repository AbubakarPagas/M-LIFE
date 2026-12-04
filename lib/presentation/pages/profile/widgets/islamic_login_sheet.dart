// ─────────────────────────────────────────────────────────────────────────────
// islamic_login_sheet.dart
//
// A beautiful Islamic-styled bottom sheet login popup.
//
// Usage — call from anywhere:
//   IslamicLoginSheet.show(context);
//
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../presentation/controllers/auth/auth_controller.dart';

// ── Colour tokens ─────────────────────────────────────────────────────────────
const _kGold      = Color(0xffCDAD80);
const _kGoldDeep  = Color(0xffA8873A);
const _kEmerald   = Color(0xff10B981);

// ─────────────────────────────────────────────────────────────────────────────

class IslamicLoginSheet {
  /// Shows the Islamic login bottom sheet.
  /// Pass [onSuccess] to execute code right after a successful sign-in.
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onSuccess,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => _IslamicLoginSheetContent(onSuccess: onSuccess),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet content
// ─────────────────────────────────────────────────────────────────────────────

class _IslamicLoginSheetContent extends StatelessWidget {
  final VoidCallback? onSuccess;
  const _IslamicLoginSheetContent({this.onSuccess});

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Safe lookup of AuthController
    AuthController? authCtrl;
    try {
      authCtrl = Get.find<AuthController>();
    } catch (_) {}

    final bgColor = isDark ? const Color(0xFF1A1A1E) : const Color(0xFFFDFCF8);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        border: Border.all(
          color: _kGold.withValues(alpha: isDark ? 0.22 : 0.18),
          width: 1,
        ),
      ),
      // Clip the geometric background pattern inside the rounded corners
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        child: Stack(
          children: [
            // ── Islamic geometric background ──────────────────────────────
            Positioned.fill(
              child: CustomPaint(
                painter: _IslamicPatternPainter(
                  color: isDark ? _kGold : cs.primary,
                  opacity: isDark ? 0.045 : 0.040,
                ),
              ),
            ),

            // ── Top radial glow ───────────────────────────────────────────
            Positioned(
              top: -40,
              left: 0,
              right: 0,
              child: Container(
                height: 200.h,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 0.9,
                    colors: [
                      _kGold.withValues(alpha: isDark ? 0.18 : 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // ── Main content ──────────────────────────────────────────────
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 32.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Drag handle ─────────────────────────────────────────
                    Center(
                      child: Container(
                        width: 44.w,
                        height: 4.h,
                        margin: EdgeInsets.symmetric(vertical: 14.h),
                        decoration: BoxDecoration(
                          color: _kGold.withValues(alpha: 0.40),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),

                    // ── Bismillah header ────────────────────────────────────
                    _BismillahHeader(isDark: isDark),

                    SizedBox(height: 20.h),

                    // ── Feature pills ───────────────────────────────────────
                    _FeaturePills(isDark: isDark, cs: cs),

                    SizedBox(height: 28.h),

                    // ── Divider with Arabic text ────────────────────────────
                    _ArabicDivider(isDark: isDark),

                    SizedBox(height: 24.h),

                    // ── Google Sign-In button ───────────────────────────────
                    if (authCtrl != null)
                      _GoogleButton(
                        authCtrl: authCtrl,
                        isDark: isDark,
                        cs: cs,
                        onSuccess: () {
                          Navigator.of(context).pop();
                          onSuccess?.call();
                        },
                      )
                    else
                      _GoogleButtonPlaceholder(
                        isDark: isDark,
                        cs: cs,
                        onSuccess: onSuccess,
                      ),

                    SizedBox(height: 20.h),

                    // ── Guest continue link ─────────────────────────────────
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        'Continue as Guest',
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 12.sp,
                          color: (isDark ? Colors.white : Colors.black)
                              .withValues(alpha: 0.38),
                          decoration: TextDecoration.underline,
                          decorationColor: (isDark ? Colors.white : Colors.black)
                              .withValues(alpha: 0.22),
                        ),
                      ),
                    ),

                    SizedBox(height: 8.h),

                    // ── Privacy note ────────────────────────────────────────
                    Text(
                      'By signing in you agree to our Privacy Policy',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 10.sp,
                        color: (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.26),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bismillah + Mosque icon header
// ─────────────────────────────────────────────────────────────────────────────

class _BismillahHeader extends StatelessWidget {
  final bool isDark;
  const _BismillahHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // App logo in golden ring
        Container(
          width: 72.r,
          height: 72.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _kGold.withValues(alpha: 0.22),
                _kGoldDeep.withValues(alpha: 0.08),
              ],
            ),
            border: Border.all(
              color: _kGold.withValues(alpha: isDark ? 0.45 : 0.35),
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: Padding(
              padding: EdgeInsets.all(10.r),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),

        SizedBox(height: 14.h),

        SizedBox(height: 6.h),

        // English title
        Text(
          'Welcome Back',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'kufi',
            fontSize: 22.sp,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            letterSpacing: -0.3,
          ),
        ),

        SizedBox(height: 4.h),

        // Subtitle
        Text(
          'Sign in to unlock your full Islamic journey',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'kufi',
            fontSize: 12.sp,
            color: (isDark ? Colors.white : Colors.black)
                .withValues(alpha: 0.42),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature pills row (what you unlock by signing in)
// ─────────────────────────────────────────────────────────────────────────────

class _FeaturePills extends StatelessWidget {
  final bool isDark;
  final ColorScheme cs;
  const _FeaturePills({required this.isDark, required this.cs});

  @override
  Widget build(BuildContext context) {
    final features = [
      (Icons.bookmark_rounded,       'Bookmarks',    _kGold),
      (Icons.track_changes_rounded,  'Progress',     _kEmerald),
      (Icons.hub_rounded,            'Ummah Feed',   cs.primary),
      (Icons.star_rounded,           'Premium',      const Color(0xff6C63FF)),
    ];

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      alignment: WrapAlignment.center,
      children: features.map((f) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: f.$3.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: f.$3.withValues(alpha: isDark ? 0.28 : 0.20),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(f.$1, color: f.$3, size: 13.r),
              SizedBox(width: 5.w),
              Text(
                f.$2,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: f.$3,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Divider with Arabic calligraphy text
// ─────────────────────────────────────────────────────────────────────────────

class _ArabicDivider extends StatelessWidget {
  final bool isDark;
  const _ArabicDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final lineColor =
        (isDark ? Colors.white : Colors.black).withValues(alpha: 0.10);

    return Row(
      children: [
        Expanded(child: Divider(color: lineColor, thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            '✦  تسجيل الدخول  ✦',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'naskh',
              fontSize: 11.sp,
              color: _kGold.withValues(alpha: isDark ? 0.65 : 0.55),
            ),
          ),
        ),
        Expanded(child: Divider(color: lineColor, thickness: 1)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Google Sign-In button
// ─────────────────────────────────────────────────────────────────────────────

class _GoogleButton extends StatelessWidget {
  final AuthController authCtrl;
  final bool isDark;
  final ColorScheme cs;
  final VoidCallback onSuccess;

  const _GoogleButton({
    required this.authCtrl,
    required this.isDark,
    required this.cs,
    required this.onSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = authCtrl.isLoading.value;

      return Column(
        children: [
          // ── Button ───────────────────────────────────────────────────────
          GestureDetector(
            onTap: isLoading
                ? null
                : () async {
                    final success = await authCtrl.signInWithGoogle();
                    if (success) onSuccess();
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 15.h),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: isLoading ? 0.06 : 0.09)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.16)
                      : Colors.black.withValues(alpha: 0.11),
                  width: 1,
                ),
                boxShadow: isLoading
                    ? []
                    : [
                        BoxShadow(
                          color:
                              Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: _kGold.withValues(alpha: 0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: isLoading
                  ? SizedBox(
                      height: 22.r,
                      child: Center(
                        child: SizedBox(
                          width: 22.r,
                          height: 22.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _GoogleLogo(size: 22.r),
                        SizedBox(width: 12.w),
                        Text(
                          'Continue with Google',
                          style: TextStyle(
                            fontFamily: 'kufi',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          // ── Error message ─────────────────────────────────────────────────
          if (authCtrl.errorMessage.value.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: Container(
                width: double.infinity,
                padding:
                    EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded,
                        color: Colors.red.shade400, size: 15.r),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        authCtrl.errorMessage.value,
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 11.sp,
                          color: Colors.red.shade400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}

// ── Placeholder when AuthController isn't ready — retries until it is ─────────

class _GoogleButtonPlaceholder extends StatefulWidget {
  final bool isDark;
  final ColorScheme cs;
  final VoidCallback? onSuccess;
  const _GoogleButtonPlaceholder({
    required this.isDark,
    required this.cs,
    this.onSuccess,
  });

  @override
  State<_GoogleButtonPlaceholder> createState() =>
      _GoogleButtonPlaceholderState();
}

class _GoogleButtonPlaceholderState extends State<_GoogleButtonPlaceholder> {
  AuthController? _authCtrl;

  @override
  void initState() {
    super.initState();
    _tryFind();
  }

  void _tryFind() {
    try {
      final ctrl = Get.find<AuthController>();
      if (mounted) setState(() => _authCtrl = ctrl);
    } catch (_) {
      // Controller not registered yet — retry after a short delay
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _tryFind();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _authCtrl;
    if (ctrl != null) {
      // Controller is now available — hand off to the real button
      return _GoogleButton(
        authCtrl: ctrl,
        isDark: widget.isDark,
        cs: widget.cs,
        onSuccess: () {
          Navigator.of(context).pop();
          widget.onSuccess?.call();
        },
      );
    }

    // Still waiting — show a subtle skeleton button (not an infinite spinner)
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 15.h),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: (widget.isDark ? Colors.white : Colors.black)
              .withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18.r,
            height: 18.r,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.cs.primary,
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            'Preparing sign-in…',
            style: TextStyle(
              fontFamily: 'kufi',
              fontSize: 14.sp,
              color: (widget.isDark ? Colors.white : Colors.black)
                  .withValues(alpha: 0.38),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Google "G" multicolour logo
// ─────────────────────────────────────────────────────────────────────────────

class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({required this.size});

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _GLogoPainter()));
}

class _GLogoPainter extends CustomPainter {
  static const _blue   = Color(0xFF4285F4);
  static const _red    = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green  = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // White background circle
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));

    final arc = r * 0.62;
    final sw  = r * 0.30;
    final p   = Paint()
      ..style      = PaintingStyle.stroke
      ..strokeCap  = StrokeCap.butt
      ..strokeWidth = sw;

    // Four coloured arcs make the circle of the G
    final segments = [
      (_blue,   -math.pi / 6,            math.pi * 2 / 6 + math.pi / 12),
      (_red,    -math.pi / 6 + math.pi * 2 / 6 + math.pi / 12,  math.pi * 5 / 6),
      (_yellow, -math.pi / 6 + math.pi * 2 / 6 + math.pi / 12 + math.pi * 5 / 6, math.pi / 3),
      (_green,  -math.pi / 6 + math.pi * 2 / 6 + math.pi / 12 + math.pi * 5 / 6 + math.pi / 3, math.pi / 6 + math.pi / 24),
    ];

    for (final s in segments) {
      p.color = s.$1;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: arc),
        s.$2,
        s.$3,
        false,
        p,
      );
    }

    // Horizontal bar of the G (blue filled rect)
    final barPaint = Paint()
      ..color = _blue
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(
        c.dx,
        c.dy - sw / 2,
        c.dx + arc,
        c.dy + sw / 2,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Islamic 8-point star tile background painter
// ─────────────────────────────────────────────────────────────────────────────

class _IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;
  const _IslamicPatternPainter({required this.color, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color      = color.withValues(alpha: opacity)
      ..style      = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    const tile = 56.0;
    final cols = (size.width / tile).ceil() + 2;
    final rows = (size.height / tile).ceil() + 2;

    for (int row = -1; row <= rows; row++) {
      for (int col = -1; col <= cols; col++) {
        final cx = col * tile + (row.isOdd ? tile / 2 : 0.0);
        final cy = row * tile.toDouble();
        _drawStar8(canvas, Offset(cx, cy), tile * 0.32, paint);
      }
    }
  }

  void _drawStar8(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    final inner = r * 0.42;
    for (int i = 0; i < 16; i++) {
      final angle = (i * math.pi / 8) - math.pi / 2;
      final rad   = i.isEven ? r : inner;
      final x = c.dx + rad * math.cos(angle);
      final y = c.dy + rad * math.sin(angle);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_IslamicPatternPainter old) => old.color != color;
}
