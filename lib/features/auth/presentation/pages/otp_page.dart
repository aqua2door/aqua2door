import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../../../core/config/dev_auth_state.dart';
import '../../../../core/config/supabase_config.dart';
import '../providers.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _otp = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otp.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 6-digit OTP.')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      if (SupabaseConfig.devBypassAuth) {
        if (_otp.text.trim() != '123456') {
          throw Exception('Invalid development OTP.');
        }
        DevAuthState.authenticated.value = true;
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      await ref.read(authRepositoryProvider).verifyOtp(
            phone: widget.phone,
            otp: _otp.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      final message = SupabaseConfig.devBypassAuth
          ? 'Invalid development OTP. Use 123456.'
          : 'Invalid or expired OTP.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Code sent to ${widget.phone}',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              TextField(
                controller: _otp,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(labelText: '6-digit OTP'),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Verify OTP',
                loading: _loading,
                onPressed: _verify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
