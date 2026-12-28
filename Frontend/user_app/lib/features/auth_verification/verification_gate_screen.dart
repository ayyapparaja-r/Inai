import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/dev_otp_banner.dart';

/// Screen 05: Dual Verification Gate — requires BOTH Mobile & Email OTP verification.
/// Renders Soft Turmeric Amber `DevOtpBanner` with 1-tap Autofill when `devOtp` is present.
class VerificationGateScreen extends ConsumerStatefulWidget {
  const VerificationGateScreen({super.key});

  @override
  ConsumerState<VerificationGateScreen> createState() => _VerificationGateScreenState();
}

class _VerificationGateScreenState extends ConsumerState<VerificationGateScreen> {
  final _mobileOtpCtrl = TextEditingController();
  final _emailOtpCtrl = TextEditingController();
  bool _verifyingMobile = false;
  bool _verifyingEmail = false;

  @override
  void dispose() {
    _mobileOtpCtrl.dispose();
    _emailOtpCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify({required bool isMobile}) async {
    final code = isMobile ? _mobileOtpCtrl.text : _emailOtpCtrl.text;
    setState(() {
      if (isMobile) {
        _verifyingMobile = true;
      } else {
        _verifyingEmail = true;
      }
    });
    final ok = await ref
        .read(authProvider.notifier)
        .verifyOtp(isMobile: isMobile, code: code);
    if (!mounted) return;
    setState(() {
      if (isMobile) {
        _verifyingMobile = false;
      } else {
        _verifyingEmail = false;
      }
    });
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 6-digit OTP code.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        title: Text(l10n.dualVerificationTitle),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: auth.isDualVerified
                        ? InaiColors.trustEmeraldSoft
                        : InaiColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: auth.isDualVerified
                          ? InaiColors.trustEmerald.withValues(alpha: 0.4)
                          : InaiColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        auth.isDualVerified
                            ? Icons.verified_user_rounded
                            : Icons.lock_outline_rounded,
                        color: auth.isDualVerified
                            ? InaiColors.trustEmerald
                            : InaiColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          auth.isDualVerified
                              ? 'Both Mobile and Email verified! You may proceed.'
                              : l10n.dualGateLockedNotice,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: auth.isDualVerified
                                    ? InaiColors.trustEmerald
                                    : InaiColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Mobile Verification Card
                _OtpCard(
                  title: l10n.mobileVerification,
                  target: auth.mobile,
                  icon: Icons.phone_android_rounded,
                  verified: auth.mobileVerified,
                  devOtp: auth.mobileDevOtp,
                  controller: _mobileOtpCtrl,
                  otpFieldKey: const Key('mobile_otp_field'),
                  verifying: _verifyingMobile,
                  onSendOtp: () => ref.read(authProvider.notifier).sendOtp(isMobile: true),
                  onVerify: () => _verify(isMobile: true),
                  onAutofill: () {
                    if (auth.mobileDevOtp != null) {
                      setState(() => _mobileOtpCtrl.text = auth.mobileDevOtp!);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Email Verification Card
                _OtpCard(
                  title: l10n.emailVerification,
                  target: auth.email,
                  icon: Icons.mark_email_read_outlined,
                  verified: auth.emailVerified,
                  devOtp: auth.emailDevOtp,
                  controller: _emailOtpCtrl,
                  otpFieldKey: const Key('email_otp_field'),
                  verifying: _verifyingEmail,
                  onSendOtp: () => ref.read(authProvider.notifier).sendOtp(isMobile: false),
                  onVerify: () => _verify(isMobile: false),
                  onAutofill: () {
                    if (auth.emailDevOtp != null) {
                      setState(() => _emailOtpCtrl.text = auth.emailDevOtp!);
                    }
                  },
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: auth.isDualVerified
                        ? () => context.go(auth.profileCompleted ? '/home' : '/wizard')
                        : null,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l10n.continueToProfile),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OtpCard extends StatelessWidget {
  const _OtpCard({
    required this.title,
    required this.target,
    required this.icon,
    required this.verified,
    required this.devOtp,
    required this.controller,
    required this.otpFieldKey,
    required this.verifying,
    required this.onSendOtp,
    required this.onVerify,
    required this.onAutofill,
  });

  final String title;
  final String target;
  final IconData icon;
  final bool verified;
  final String? devOtp;
  final TextEditingController controller;
  final Key otpFieldKey;
  final bool verifying;
  final VoidCallback onSendOtp;
  final VoidCallback onVerify;
  final VoidCallback onAutofill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: verified
              ? InaiColors.trustEmerald.withValues(alpha: 0.45)
              : InaiColors.border,
          width: verified ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: verified
                        ? InaiColors.trustEmeraldSoft
                        : InaiColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    verified ? Icons.check_circle_rounded : icon,
                    color: verified ? InaiColors.trustEmerald : InaiColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      Text(target, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: verified ? InaiColors.trustEmeraldSoft : InaiColors.amberBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    verified ? l10n.verifiedLabel : l10n.pendingLabel,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: verified
                              ? InaiColors.trustEmerald
                              : InaiColors.amberText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            if (!verified) ...[
              if (devOtp != null && devOtp!.isNotEmpty) ...[
                const SizedBox(height: 12),
                DevOtpBanner(devOtp: devOtp!, onAutofill: onAutofill),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: otpFieldKey,
                      controller: controller,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: l10n.enterOtpHint,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: verifying ? null : onVerify,
                    child: verifying
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l10n.verifyOtp),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onSendOtp,
                  child: Text(devOtp == null ? l10n.sendOtp : l10n.resendOtp),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
