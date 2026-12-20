import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../partner/presentation/partner_flow.dart';
import '../providers.dart';
import 'otp_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phone = TextEditingController(text: '9876543210');
  int _roleIndex = 0;
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  String get _normalizedPhone {
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('91') ? '+$digits' : '+91$digits';
  }

  Future<void> _sendOtp() async {
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      _showError('Enter a valid 10-digit mobile number.');
      return;
    }
    setState(() => _loading = true);
    try {
      if (SupabaseConfig.devBypassAuth) {
        if (!mounted) return;
        if (_roleIndex == 1) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PartnerFlowStart()),
          );
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OtpPage(phone: _normalizedPhone)),
        );
        return;
      }
      await ref.read(authRepositoryProvider).sendOtp(_normalizedPhone);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OtpPage(phone: _normalizedPhone)),
      );
    } catch (error) {
      final detail = error.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      _showError(detail.isEmpty
          ? 'Unable to send OTP. Check the number and try again.'
          : 'Unable to send OTP: $detail');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3F96F7), Color(0xFF1F5FEA)],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            final horizontalPadding = (size.width * 0.055).clamp(18.0, 32.0);
            final cardTop = (constraints.maxHeight * 0.29).clamp(210.0, 310.0);
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Column(
                      children: [
                        const SizedBox(height: 18),
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Tanker',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: 'Go',
                                style: TextStyle(
                                  color: Color(0xFFFFA21A),
                                  fontSize: 38,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Get Water Tankers in Pune in 1-Click!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: cardTop - 80),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F2F5),
                            borderRadius: BorderRadius.circular(34),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22000000),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 58,
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2E5EA),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => _roleIndex = 0),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 180),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: _roleIndex == 0
                                                ? const Color(0xFF2563EB)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(26),
                                          ),
                                          child: Text(
                                            'Customer Login',
                                            style: TextStyle(
                                              color: _roleIndex == 0
                                                  ? Colors.white
                                                  : const Color(0xFF64748B),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => _roleIndex = 1),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 180),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: _roleIndex == 1
                                                ? const Color(0xFF2563EB)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(26),
                                          ),
                                          child: Text(
                                            'Tanker Partner',
                                            style: TextStyle(
                                              color: _roleIndex == 1
                                                  ? Colors.white
                                                  : const Color(0xFF64748B),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              const Text(
                                'Enter Mobile Number',
                                style: TextStyle(
                                  color: Color(0xFF4B5563),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                height: 88,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0E3E8),
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                      color: const Color(0xFFD0D4DB)),
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 62,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('IN',
                                              style: TextStyle(
                                                  color: Color(0xFF20262F),
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700)),
                                          Text('+91',
                                              style: TextStyle(
                                                  color: Color(0xFF20262F),
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w800)),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: TextField(
                                        controller: _phone,
                                        keyboardType: TextInputType.phone,
                                        style: const TextStyle(
                                          color: Color(0xFF20262F),
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                        ),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          filled: false,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              SizedBox(
                                width: double.infinity,
                                height: 70,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _sendOtp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F172A),
                                    foregroundColor: Colors.white,
                                    elevation: 8,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white),
                                        )
                                      : const Text(
                                          'Send OTP  →',
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
