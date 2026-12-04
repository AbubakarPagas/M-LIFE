// ─────────────────────────────────────────────────────────────────────────────
// profile_header.dart  — Profile header with guest/authenticated states
// ─────────────────────────────────────────────────────────────────────────────

import 'package:avatar_glow/avatar_glow.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../presentation/controllers/auth/auth_controller.dart';
import '../controller/profile_controller.dart';
import 'islamic_login_sheet.dart';

// ── Shared colour tokens ───────────────────────────────────────────────────────
const kGold       = Color(0xffCDAD80);
const kGoldLight  = Color(0xffE8C97A);
const kGoldDeep   = Color(0xffA8873A);
const kGreen      = Color(0xff2E7D52);
const kGreenLight = Color(0xff4CAF50);
const kEmerald    = Color(0xff10B981);
const kDeepBlue   = Color(0xff1A2744);
const kParchment  = Color(0xffFDF6E3);

// ─────────────────────────────────────────────────────────────────────────────

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final profileCtrl = Get.find<ProfileController>();
    final cs     = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Safe lookup — if AuthController isn't ready yet, fall back to guest UI
    AuthController? authCtrl;
    try {
      authCtrl = Get.find<AuthController>();
    } catch (_) {}

    // No AuthController at all — show guest sign-in state directly
    if (authCtrl == null) {
      return _buildGuestUI(context, cs, isDark, null);
    }

    return Obx(() {
      // While loading (Firebase stream hasn't fired yet) also show guest UI
      if (authCtrl!.status.value == AuthStatus.loading) {
        return _buildGuestUI(context, cs, isDark, authCtrl);
      }

      final isAuthenticated = authCtrl.isAuthenticated;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAuthenticated)
              _AuthenticatedAvatar(photoURL: authCtrl.photoURL)
            else
              _GuestAvatar(),

            SizedBox(height: 10.h),

            if (isAuthenticated) ...[
              Text(
                authCtrl.displayName.isNotEmpty
                    ? authCtrl.displayName
                    : profileCtrl.userName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'kufi',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.email_outlined,
                    size: 11.r,
                    color: (isDark ? Colors.white : Colors.black)
                        .withValues(alpha: 0.42),
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: Text(
                      authCtrl.email,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'kufi',
                        fontSize: 11.sp,
                        color: (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.42),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              _EditProfileButton(
                onTap: () => _showEditSheet(context, profileCtrl, authCtrl!),
                cs: cs,
                isDark: isDark,
              ),
            ] else
              ..._guestContent(context, cs, isDark, authCtrl),
          ],
        ),
      );
    });
  }

  /// Guest greeting + sign-in pill — extracted so both the Obx and the
  /// no-auth-controller path can reuse the same layout.
  Widget _buildGuestUI(
    BuildContext context,
    ColorScheme cs,
    bool isDark,
    AuthController? authCtrl,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GuestAvatar(),
          SizedBox(height: 10.h),
          ..._guestContent(context, cs, isDark, authCtrl),
        ],
      ),
    );
  }

  List<Widget> _guestContent(
    BuildContext context,
    ColorScheme cs,
    bool isDark,
    AuthController? authCtrl,
  ) {
    return [
      Text(
        'Welcome, Guest',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'kufi',
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : const Color(0xFF1A1A1A),
        ),
      ),
      SizedBox(height: 4.h),
      Text(
        'Sign in to unlock your full journey',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'kufi',
          fontSize: 11.sp,
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.42),
        ),
      ),
      SizedBox(height: 16.h),
      _SignInPillButton(
        isDark: isDark,
        cs: cs,
        onTap: () => IslamicLoginSheet.show(context),
      ),
    ];
  }

  // ── Edit bottom sheet ──────────────────────────────────────────────────────

  void _showEditSheet(
    BuildContext context,
    ProfileController profileCtrl,
    AuthController authCtrl,
  ) {
    final nameCtrl = TextEditingController(
      text: authCtrl.isAuthenticated
          ? authCtrl.displayName
          : profileCtrl.userName,
    );
    final cs = Theme.of(context).colorScheme;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 32.h),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          border: Border.all(color: kGold.withValues(alpha: 0.22), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            Text(
              'تعديل الملف الشخصي',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'naskh',
                fontSize: 13.sp,
                color: kGold,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Edit Profile',
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).hintColor,
              ),
            ),
            SizedBox(height: 20.h),
            _EditField(
              controller: nameCtrl,
              label: 'Full Name',
              icon: Icons.person_outline_rounded,
            ),
            SizedBox(height: 8.h),
            // Email is read-only for Google accounts
            if (authCtrl.isAuthenticated)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 12.r,
                      color: cs.primary.withValues(alpha: 0.5),
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        'Email is managed by your Google account.',
                        style: TextStyle(
                          fontFamily: 'kufi',
                          fontSize: 10.5.sp,
                          color: Theme.of(context).hintColor.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () async {
                  await profileCtrl.updateProfile(
                    name: nameCtrl.text,
                    email: authCtrl.isAuthenticated
                        ? authCtrl.email
                        : profileCtrl.userEmail,
                  );
                  Get.back();
                },
                child: Text(
                  'Save Changes',
                  style: TextStyle(
                    fontFamily: 'kufi',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

// ── Authenticated avatar (Google profile photo or fallback icon) ───────────────

class _AuthenticatedAvatar extends StatelessWidget {
  final String? photoURL;
  const _AuthenticatedAvatar({this.photoURL});

  @override
  Widget build(BuildContext context) {
    return AvatarGlow(
      duration: const Duration(seconds: 2),
      glowColor: kGold,
      glowRadiusFactor: 0.20,
      repeat: true,
      startDelay: const Duration(milliseconds: 400),
      child: Container(
        width: 95.r,
        height: 95.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: kGold.withValues(alpha: 0.55),
            width: 2.5,
          ),
        ),
        child: ClipOval(
          child: photoURL != null && photoURL!.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: photoURL!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: kGold.withValues(alpha: 0.08),
                    child: Icon(
                      Icons.person_rounded,
                      size: 36.r,
                      color: kGold,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: kGold.withValues(alpha: 0.08),
                    child: Icon(
                      Icons.person_rounded,
                      size: 36.r,
                      color: kGold,
                    ),
                  ),
                )
              : Container(
                  color: kGold.withValues(alpha: 0.08),
                  child: Icon(
                    Icons.person_rounded,
                    size: 36.r,
                    color: kGold,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Guest avatar ──────────────────────────────────────────────────────────────

class _GuestAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 90.r,
      height: 90.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark
            ? kGold.withValues(alpha: 0.10)
            : kGold.withValues(alpha: 0.07),
        border: Border.all(
          color: kGold.withValues(alpha: 0.30),
          width: 2,
        ),
      ),
      child: Icon(
        Icons.person_outline_rounded,
        size: 42.r,
        color: kGold.withValues(alpha: 0.65),
      ),
    );
  }
}

// ── Sign-in pill button (opens the Islamic login sheet) ───────────────────────

class _SignInPillButton extends StatelessWidget {
  final bool isDark;
  final ColorScheme cs;
  final VoidCallback onTap;

  const _SignInPillButton({
    required this.isDark,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              cs.primary,
              cs.primary.withValues(alpha: 0.80),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30.r),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.login_rounded, color: Colors.white, size: 15.r),
            SizedBox(width: 8.w),
            Text(
              'Sign In',
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Edit Profile pill button ───────────────────────────────────────────────────

class _EditProfileButton extends StatelessWidget {
  final VoidCallback onTap;
  final ColorScheme cs;
  final bool isDark;

  const _EditProfileButton({
    required this.onTap,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: isDark ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(
            color: cs.primary.withValues(alpha: isDark ? 0.35 : 0.22),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_rounded, color: cs.primary, size: 13.r),
            SizedBox(width: 6.w),
            Text(
              'Edit Profile',
              style: TextStyle(
                fontFamily: 'kufi',
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: cs.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Edit text field ────────────────────────────────────────────────────────────

class _EditField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;

  const _EditField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontFamily: 'kufi',
        fontSize: 14.sp,
        color: Theme.of(context).hintColor,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontFamily: 'kufi',
          fontSize: 13.sp,
          color: Theme.of(context).hintColor.withValues(alpha: 0.55),
        ),
        prefixIcon: Icon(icon, color: cs.primary, size: 18.r),
        filled: true,
        fillColor: cs.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: cs.primary.withValues(alpha: 0.18),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: kGold, width: 1.5),
        ),
      ),
    );
  }
}
