import 'package:flutter/material.dart';

class SetupRequiredPage extends StatelessWidget {
  const SetupRequiredPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supabase setup required')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Run the app with SUPABASE_URL and SUPABASE_ANON_KEY supplied using --dart-define.\n\nNever add a Supabase service_role key to a client application.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
