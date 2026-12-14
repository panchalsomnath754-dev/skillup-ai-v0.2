import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../app_state.dart';
import '../config.dart';
import '../services/auth_service.dart';
import '../services/repository.dart';
import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Razorpay? _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _onSuccess(PaymentSuccessResponse r) async {
    await Repository.setPlan('pro');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment successful: ${r.paymentId ?? ""}')),
    );
  }

  void _onError(PaymentFailureResponse r) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment failed: ${r.message ?? r.code}')),
    );
  }

  void _openCheckout() {
    if (!AppConfig.paymentsEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Add RAZORPAY_KEY_ID with --dart-define to enable real payments.',
          ),
        ),
      );
      return;
    }
    final state = AppState.instance;
    _razorpay?.open({
      'key': AppConfig.razorpayKeyId,
      'amount': 19900, // paise: 199 INR
      'currency': 'INR',
      'name': 'SkillUp AI',
      'description': 'SkillUp Pro - monthly',
      'prefill': {
        'name': state.profile.name,
        'email': AuthService.user?.email ?? '',
      },
      'theme': {'color': '#5B4BFF'},
    });
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Your progress is saved to your account.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok != true) return;
    await Repository.save();
    AppState.instance.resetLocal();
    await AuthService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final email = AuthService.user?.email ??
        (AuthService.user?.isAnonymous == true ? 'Guest account' : '');
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
              children: [
                const Text('You',
                    style: TextStyle(
                        fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                const SizedBox(height: 3),
                const Text('Your plan, your progress, your settings.',
                    style: TextStyle(fontSize: 13.5, color: AppColors.muted)),
                const SizedBox(height: 18),
                CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.primary2],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              (state.profile.name.isEmpty
                                      ? 'S'
                                      : state.profile.name.substring(0, 1))
                                  .toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.profile.name.isEmpty
                                      ? 'Your name'
                                      : state.profile.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800, fontSize: 16),
                                ),
                                Text(
                                  '${state.profile.level} · ${state.profile.goal}',
                                  style: const TextStyle(
                                      fontSize: 12.5, color: AppColors.muted),
                                ),
                                if (email.isNotEmpty)
                                  Text(email,
                                      style: const TextStyle(
                                          fontSize: 11.5, color: AppColors.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28, color: AppColors.line),
                      const Text('Learning',
                          style: TextStyle(fontSize: 12, color: AppColors.muted)),
                      Text(state.roadmap?.skill ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      const Text('Weekly time',
                          style: TextStyle(fontSize: 12, color: AppColors.muted)),
                      Text('${state.profile.hoursPerWeek} hours',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text('Progress',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _MiniStat(
                        value: '${(state.progress * 100).round()}%', label: 'Complete'),
                    const SizedBox(width: 10),
                    _MiniStat(value: '${state.streak}', label: 'Streak'),
                    const SizedBox(width: 10),
                    _MiniStat(value: '${state.doneCount}', label: 'Steps done'),
                  ],
                ),
                const SizedBox(height: 22),
                const Text('SkillUp Pro',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF101223), Color(0xFF2B2350)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Unlock the full mentor',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16)),
                      const SizedBox(height: 5),
                      const Text(
                        'Unlimited AI chat, project code review and a resume review. ${AppConfig.proPriceLabel}.',
                        style: TextStyle(
                            color: Color(0xCCFFFFFF), fontSize: 12.5, height: 1.45),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _openCheckout,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF101223),
                            minimumSize: const Size.fromHeight(46),
                          ),
                          child: const Text('Upgrade with Razorpay'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text('Settings',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2)),
                const SizedBox(height: 10),
                CardBox(
                  child: Column(
                    children: [
                      _RowButton(
                        label: 'Sign out',
                        icon: Icons.logout,
                        onTap: _signOut,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text('SkillUp AI v0.1.0',
                      style: TextStyle(fontSize: 11, color: Color(0xFFA2A8BA))),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  const _MiniStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            Text(label.toUpperCase(),
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                    letterSpacing: 0.4)),
          ],
        ),
      ),
    );
  }
}

class _RowButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _RowButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 19, color: AppColors.muted),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
            const Spacer(),
            const Icon(Icons.chevron_right, size: 19, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
