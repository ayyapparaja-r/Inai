import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/admin_api_client.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController =
      TextEditingController(text: 'superadmin@inaimatrimony.in');
  final _passwordController = TextEditingController(text: 'Admin@123');
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit({bool preferMock = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(adminAuthProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
          preferMock: preferMock,
        );
    if (ok && mounted) {
      context.go('/admin/dashboard');
    }
  }

  void _fillDemo(String email, String password) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(adminAuthProvider);

    return Scaffold(
      backgroundColor: AdminColors.warmIvoryBlush,
      body: Row(
        children: [
          // Left Heritage Branding Panel
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AdminColors.kumkumMaroon,
                    AdminColors.deepSilkBurgundy,
                  ],
                ),
              ),
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AdminColors.deepSilkBurgundy,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AdminColors.bridalGold,
                            width: 1.8,
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AdminColors.bridalGold,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inai Matrimony',
                            style: AdminTheme.displayTitle(
                              fontSize: 22,
                              color: AdminColors.pureWarmWhite,
                            ),
                          ),
                          const Text(
                            'WEB-ONLY ADMIN GOVERNANCE PORTAL',
                            style: TextStyle(
                              color: AdminColors.bridalGold,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'Trusted Matchmaking\nGovernance & Moderation',
                    style: AdminTheme.displayTitle(
                      fontSize: 34,
                      color: AdminColors.pureWarmWhite,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Centralized operations console for member verification oversight, '
                    'photo & bio moderation, abuse triage, dynamic multi-language master data, '
                    'and immutable compliance audit trails.',
                    style: TextStyle(
                      color: AdminColors.pureWarmWhite.withValues(alpha: 0.85),
                      fontSize: 14.5,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: const [
                      _ScopeChip(label: 'ROLE_ADMIN_SUPER_ADMIN'),
                      _ScopeChip(label: 'ROLE_ADMIN_MODERATOR'),
                      _ScopeChip(label: 'ROLE_ADMIN_SUPPORT_AGENT'),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AdminColors.bridalGold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AdminColors.bridalGold,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'API Endpoint: ${EnvConfig.apiBaseUrl}/api/v1/admin/** — Strict RBAC isolation enforced.',
                            style: TextStyle(
                              color: AdminColors.pureWarmWhite
                                  .withValues(alpha: 0.85),
                              fontSize: 12,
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

          // Right Dedicated Admin Auth Form
          Expanded(
            flex: 6,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      color: AdminColors.pureWarmWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AdminColors.border),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0F8B0E3A),
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Admin Sign In',
                            style: AdminTheme.displayTitle(fontSize: 26),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Authenticate with an authorized ROLE_ADMIN_* operator account.',
                            style: TextStyle(
                              color: AdminColors.warmSlate,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // RBAC Scope Notice Banner
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AdminColors.softTurmericBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AdminColors.bridalGold
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.admin_panel_settings_rounded,
                                  size: 18,
                                  color: AdminColors.softTurmericText,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'RBAC Protected Route: Standard member tokens (ROLE_USER) are rejected. '
                                    'Every action is recorded in the immutable Admin Audit Log.',
                                    style: TextStyle(
                                      color: AdminColors.softTurmericText,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),

                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Admin Email',
                              prefixIcon: Icon(Icons.email_outlined, size: 19),
                            ),
                            validator: (v) => (v == null || !v.contains('@'))
                                ? 'Enter a valid admin email address'
                                : null,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon:
                                  const Icon(Icons.lock_outline, size: 19),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 19,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 4)
                                ? 'Enter your admin password'
                                : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),

                          if (auth.error != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AdminColors.dangerSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                auth.error!,
                                style: const TextStyle(
                                  color: AdminColors.dangerRed,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 22),
                          ElevatedButton(
                            onPressed: auth.isLoading ? null : () => _submit(),
                            child: auth.isLoading
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Sign In to Admin Portal'),
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 14),
                          const Text(
                            'Quick Demo Credentials (Click to Prefill)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AdminColors.warmSlate,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _DemoRoleChip(
                                role: 'SUPER_ADMIN',
                                email: 'superadmin@inaimatrimony.in',
                                onTap: () => _fillDemo(
                                  'superadmin@inaimatrimony.in',
                                  'Admin@123',
                                ),
                              ),
                              _DemoRoleChip(
                                role: 'MODERATOR',
                                email: 'moderator@inaimatrimony.in',
                                onTap: () => _fillDemo(
                                  'moderator@inaimatrimony.in',
                                  'Mod@123',
                                ),
                              ),
                              _DemoRoleChip(
                                role: 'SUPPORT_AGENT',
                                email: 'support@inaimatrimony.in',
                                onTap: () => _fillDemo(
                                  'support@inaimatrimony.in',
                                  'Support@123',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AdminColors.pureWarmWhite.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AdminColors.bridalGold.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AdminColors.bridalGoldSoft,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _DemoRoleChip extends StatelessWidget {
  const _DemoRoleChip({
    required this.role,
    required this.email,
    required this.onTap,
  });

  final String role;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AdminColors.warmIvoryBlush,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role,
              style: const TextStyle(
                color: AdminColors.kumkumMaroon,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              email,
              style: const TextStyle(
                color: AdminColors.warmSlate,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
