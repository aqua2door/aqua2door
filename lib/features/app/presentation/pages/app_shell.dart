import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/dev_auth_state.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/providers.dart';
import 'splash_page.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _splashComplete = false;

  @override
  Widget build(BuildContext context) {
    if (!_splashComplete) {
      return SplashPage(onComplete: () {
        setState(() => _splashComplete = true);
      });
    }

    if (SupabaseConfig.devBypassAuth) {
      return ValueListenableBuilder<bool>(
        valueListenable: DevAuthState.authenticated,
        builder: (_, authenticated, __) {
          if (!authenticated) return const LoginPage();
          return const CustomerHomePage();
        },
      );
    }

    final session = ref.watch(authSessionProvider);
    if (session.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session.valueOrNull == null) return const LoginPage();
    return const CustomerHomePage();
  }
}

class CustomerHomePage extends ConsumerStatefulWidget {
  const CustomerHomePage({super.key});

  @override
  ConsumerState<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends ConsumerState<CustomerHomePage> {
  bool _profileComplete = false;

  @override
  Widget build(BuildContext context) {
    final phone = SupabaseConfig.devBypassAuth
        ? null
        : ref.watch(supabaseClientProvider).auth.currentUser?.phone;

    return Scaffold(
      body: _profileComplete
          ? _CustomerBookingPage(phone: phone)
          : _ProfileAddressPage(
              onComplete: () => setState(() => _profileComplete = true),
            ),
    );
  }
}

class _ProfileAddressPage extends StatefulWidget {
  const _ProfileAddressPage({required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<_ProfileAddressPage> createState() => _ProfileAddressPageState();
}

class _ProfileAddressPageState extends State<_ProfileAddressPage> {
  final _name = TextEditingController(text: 'Prem Wadkar');
  final _address =
      TextEditingController(text: 'Balaji Heritage, A-Wing, Lohegaon');
  final _gst = TextEditingController(text: '27AABCB1234F1Z5');
  String _deliveryType = 'Society';

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _gst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: Colors.white,
            child: const Text(
              '📍 Balaji Heritage, Lohegaon\nPune, Maharashtra 411047',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Container(
            height: 110,
            color: const Color(0xFFE0F2FE),
            alignment: Alignment.center,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '● Deliver Water Here (TankerGo Drop Pin)',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12),
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const Text('Complete Your Profile',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900)),
                  const Text(
                      'One-time setup for fast, hassle-free tanker delivery',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _name,
                    decoration:
                        const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  const Text('Delivery Type',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                          value: 'Society', label: Text('Housing Society')),
                      ButtonSegment(
                          value: 'Home', label: Text('Individual Home')),
                      ButtonSegment(
                          value: 'Site', label: Text('Commercial / Site')),
                    ],
                    selected: {_deliveryType},
                    onSelectionChanged: (values) =>
                        setState(() => _deliveryType = values.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _address,
                    decoration: const InputDecoration(
                        labelText: 'Building / Society Name & Wing'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _gst,
                    decoration: const InputDecoration(
                        labelText: 'GST Number (Optional for Society Invoice)'),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () {
                      if (_name.text.trim().isEmpty ||
                          _address.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please complete required fields')),
                        );
                        return;
                      }
                      widget.onComplete();
                    },
                    child: const Text('Save & Search for Tankers →'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerBookingPage extends StatefulWidget {
  const _CustomerBookingPage({required this.phone});

  final String? phone;

  @override
  State<_CustomerBookingPage> createState() => _CustomerBookingPageState();
}

class _CustomerBookingPageState extends State<_CustomerBookingPage> {
  int _liters = 10000;
  String _category = 'Potable / Drinking';
  bool _today = true;
  String _schedulePlan = '1 Month Plan';
  DateTime _startDate = DateTime(2026, 12, 9);

  String get _startDateLabel =>
      '${_startDate.month.toString().padLeft(2, '0')}/${_startDate.day.toString().padLeft(2, '0')}/${_startDate.year}';

  Future<void> _pickStartDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) setState(() => _startDate = selected);
  }

  void _openOrders() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CustomerOrdersPage()),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CustomerProfilePage()),
    );
  }

  void _openNotifications() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notifications',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.local_shipping),
              title: Text('Tanker is en route'),
              subtitle: Text('Order #TG-9482 • ETA 15 mins'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            color: Colors.white,
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📍 Balaji Heritage, Lohegaon',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w900)),
                      Text('Pune 411047 • Gate No. 2',
                          style: TextStyle(
                              fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _openOrders,
                  child: const Text('📦 My Orders'),
                ),
                IconButton(
                  tooltip: 'Profile',
                  onPressed: _openProfile,
                  icon: const Icon(Icons.person_outline),
                ),
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: _openNotifications,
                  icon: const Icon(Icons.notifications_none),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Book a tanker',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('⏱️ For Today')),
                      ButtonSegment(value: false, label: Text('📅 Schedule')),
                    ],
                    selected: {_today},
                    onSelectionChanged: (values) =>
                        setState(() => _today = values.first),
                  ),
                  if (!_today) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFC7D2FE)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Expanded(
                                child: Text('▣ Schedule & Subscription Plan',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w900)),
                              ),
                              Text('Flexible Plans',
                                  style: TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (final plan in [
                                'Single Date',
                                '15 Days Plan',
                                '1 Month Plan'
                              ])
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () =>
                                          setState(() => _schedulePlan = plan),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _schedulePlan == plan
                                              ? const Color(0xFF2563EB)
                                              : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          plan,
                                          style: TextStyle(
                                            color: _schedulePlan == plan
                                                ? Colors.white
                                                : const Color(0xFF334155),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _pickStartDate,
                                    borderRadius: BorderRadius.circular(8),
                                    child: IgnorePointer(
                                      child: InputDecorator(
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          labelText: 'Start Date',
                                          suffixIcon:
                                              Icon(Icons.calendar_month),
                                        ),
                                        child: Text(_startDateLabel,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                      isDense: true,
                                      labelText: 'Daily Time Slot',
                                      hintText: '07:00 AM - 09:00 AM'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '▣ Daily auto-dispatch • Pause or skip any day up to 2 hrs prior.',
                            style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF0369A1),
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF059669),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                      '🔥 3% Subscription Offer Applied',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 11)),
                                ),
                                Text('You Save ₹1,080',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text('Water type',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Potable / Drinking',
                        label: Text('Potable'),
                      ),
                      ButtonSegment(
                        value: 'Borewell / Utility',
                        label: Text('Utility'),
                      ),
                    ],
                    selected: {_category},
                    onSelectionChanged: (values) =>
                        setState(() => _category = values.first),
                  ),
                  const SizedBox(height: 16),
                  const Text('Tanker size',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    children: [5000, 10000, 20000].map((liters) {
                      final selected = liters == _liters;
                      final fare =
                          liters == 5000 ? 800 : liters == 10000 ? 1200 : 2100;
                      final label =
                          liters == 5000 ? 'Mini' : liters == 10000 ? 'Standard' : 'Jumbo';
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            onTap: () => setState(() => _liters = liters),
                            child: Container(
                              height: 82,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFFEFF6FF)
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF2563EB)
                                      : const Color(0xFFE2E8F0),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('$liters L',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900)),
                                  Text(label,
                                      style: const TextStyle(fontSize: 10)),
                                  Text('₹$fare',
                                      style: const TextStyle(
                                          color: Color(0xFF2563EB),
                                          fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  if (!_today)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        _schedulePlan == '15 Days Plan'
                            ? '1/day × 15d = 15 Tankers (incl. 10% Tax & 3% offer)'
                            : _schedulePlan == '1 Month Plan'
                                ? '1/day × 30d = 30 Tankers (incl. 10% Tax & 3% offer)'
                                : '1 × $_liters L • selected date',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 11),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text('Estimated fare: ₹${_liters == 5000
                      ? 800
                      : _liters == 10000
                          ? 1200
                          : 2100}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FindTankersPage(
                            liters: _liters,
                            category: _category,
                          ),
                        ),
                      );
                    },
                    child: Text(_today
                        ? 'Find Tankers • 1 × $_liters L (₹${_liters == 5000 ? 800 : _liters == 10000 ? 1200 : 2100}) →'
                        : 'Schedule • 1 × $_liters L (₹${_liters == 5000 ? 800 : _liters == 10000 ? 1320 : 2310}) →'),
                  ),
                ],
              ),
            ),
          ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FindTankersPage extends StatefulWidget {
  const FindTankersPage({
    super.key,
    required this.liters,
    required this.category,
  });

  final int liters;
  final String category;

  @override
  State<FindTankersPage> createState() => _FindTankersPageState();
}

class CustomerProfilePage extends StatelessWidget {
  const CustomerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Order History', 'View past bookings, invoices, and reorder'),
      ('Favorite Vendors', 'Om Sai, etc. saved for priority match'),
      ('Saved Addresses', 'Balaji Heritage, office, etc.'),
      ('Payment Methods', 'Saved UPI IDs, credit/debit cards'),
      ('Refund Status', 'Track cancellations and guaranteed refunds'),
      ('GST Details', 'Society/company invoice settings'),
      ('Help & Support', 'Chat, raise issue, or call helpdesk'),
      ('Language Preference', 'English'),
      ('Terms & Privacy Policy', ''),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: const Row(
              children: [
                CircleAvatar(radius: 28, child: Icon(Icons.person)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Prem Wadkar',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                      Text('+91 98765 43210'),
                      Text('Account Type: Housing Society (Premises)',
                          style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Order & Activity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final item in items.take(3))
            Card(
              child: ListTile(
                title: Text(item.$1,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(item.$2),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          const SizedBox(height: 8),
          const Text('Payments & Billing',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final item in items.skip(3).take(3))
            Card(
              child: ListTile(
                title: Text(item.$1,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(item.$2),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          const SizedBox(height: 8),
          const Text('App Settings & Help',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final item in items.skip(6))
            Card(
              child: ListTile(
                title: Text(item.$1,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: item.$2.isEmpty ? null : Text(item.$2),
                trailing: item.$1 == 'Language Preference'
                    ? const Text('English',
                        style: TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.w800))
                    : const Icon(Icons.chevron_right),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                side: const BorderSide(color: Color(0xFFFCA5A5)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Logout'),
                        content:
                            const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFDC2626)),
                            onPressed: () =>
                                Navigator.pop(dialogContext, true),
                            child: const Text('Logout'),
                          ),
                        ],
                      ),
                    ) ??
                    false;
                if (!confirmed || !context.mounted) return;
                if (SupabaseConfig.devBypassAuth) {
                  DevAuthState.reset();
                } else {
                  await Supabase.instance.client.auth.signOut();
                }
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout',
                  style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomerOrdersPage extends StatelessWidget {
  const CustomerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📦 My Orders & Subscriptions'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text('● CURRENT ACTIVE ORDER',
              style:
                  TextStyle(color: Colors.green, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Card(
            color: const Color(0xFFECFDF5),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Order #TG-9482',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                      Chip(label: Text('En Route • 15 mins')),
                    ],
                  ),
                  const Text('1 × 10,000 L Potable • ₹1,320'),
                  const Text('Vendor: Om Sai Water Suppliers'),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () {},
                    child: const Text('🚛 Track Live Tanker →'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('🔄 ACTIVE SUBSCRIPTION TRACKER',
              style: TextStyle(
                  color: Colors.indigo, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Card(
            color: const Color(0xFFEEF2FF),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('30-Day Society Plan • #TG-SUB-104',
                      style: TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text('Start: 08 Dec 2026'),
                  const Text('End: 01 Jan 2027'),
                  const SizedBox(height: 10),
                  const Text('Daily Quota: 3 Tankers / Carried: 0',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  const Text('12/08/2026 (Today) • 3 Delivered • 1 Remaining',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  _TripRow('Tanker #1', '07:15 AM', 'Photo Proof ✓'),
                  _TripRow('Tanker #2', '07:45 AM', 'Photo Proof ✓'),
                  _TripRow('Tanker #3', '05:00 PM', 'Remaining'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('PREVIOUS ORDERS (REPEAT VENDOR)',
              style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Om Sai Water Suppliers (Ram)',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('05 Dec 2026 • 1 × 10,000 L • ★4.9'),
              trailing: FilledButton(
                onPressed: () {},
                child: const Text('Repeat'),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Shree Ganesh Water Supply',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('01 Dec 2026 • 2 × 10,000 L'),
              trailing: FilledButton(
                onPressed: () {},
                child: const Text('Repeat'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow(this.name, this.time, this.status);
  final String name;
  final String time;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        children: [
          Expanded(child: Text('$name • $time')),
          Text(status,
              style: const TextStyle(
                  color: Colors.green, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _FindTankersPageState extends State<FindTankersPage> {
  bool _searching = true;
  int? _selectedVendor;
  Timer? _timer;

  final _vendors = const [
    ('Om Sai Water Suppliers', 'MH 12 RT 1104', 4.8, 12),
    ('Shree Ganesh Water Supply', 'MH 12 QW 4589', 4.7, 18),
    ('Varad Aqua Logistics', 'MH 14 JK 7820', 4.6, 24),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _searching = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _fare =>
      widget.liters == 5000 ? 800 : widget.liters == 10000 ? 1200 : 2100;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find tankers')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              color: const Color(0xFFE0F2FE),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.withValues(alpha: 0.12),
                          ),
                        ),
                        const Icon(Icons.location_on,
                            color: Colors.blue, size: 42),
                        const Icon(Icons.local_shipping,
                            color: Colors.orange, size: 28),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_searching
                        ? 'Searching nearby tankers...'
                        : 'Nearby tankers found'),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: _searching
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        '${widget.category} • ${widget.liters} L • ₹$_fare',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      for (var i = 0; i < _vendors.length; i++)
                        Card(
                          child: RadioListTile<int>(
                            value: i,
                            groupValue: _selectedVendor,
                            onChanged: (value) =>
                                setState(() => _selectedVendor = value),
                            title: Text(_vendors[i].$1),
                            subtitle: Text(
                              '${_vendors[i].$2} • ${_vendors[i].$4} min',
                            ),
                            secondary: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.orange, size: 18),
                                Text('${_vendors[i].$3}'),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _selectedVendor == null
                            ? null
                            : () {
                                final vendor = _vendors[_selectedVendor!];
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BookingConfirmationPage(
                                      vendor: vendor.$1,
                                      vehicle: vendor.$2,
                                      liters: widget.liters,
                                      fare: _fare,
                                    ),
                                  ),
                                );
                              },
                        child: const Text('Continue booking'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class BookingConfirmationPage extends StatelessWidget {
  const BookingConfirmationPage({
    super.key,
    required this.vendor,
    required this.vehicle,
    required this.liters,
    required this.fare,
  });

  final String vendor;
  final String vehicle;
  final int liters;
  final int fare;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm booking')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.verified, color: Colors.green, size: 72),
          const SizedBox(height: 12),
          const Text(
            'Review and confirm',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 24),
          ListTile(title: const Text('Tanker'), subtitle: Text(vendor)),
          ListTile(title: const Text('Vehicle'), subtitle: Text(vehicle)),
          ListTile(title: const Text('Quantity'), subtitle: Text('$liters L')),
          ListTile(title: const Text('Fare'), subtitle: Text('₹$fare')),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RequestSentPage(
                    vendor: vendor,
                    vehicle: vehicle,
                    liters: liters,
                    fare: fare,
                  ),
                ),
              );
            },
            child: const Text('Confirm booking'),
          ),
        ],
      ),
    );
  }
}

class RequestSentPage extends StatelessWidget {
  const RequestSentPage({
    super.key,
    required this.vendor,
    required this.vehicle,
    required this.liters,
    required this.fare,
  });

  final String vendor;
  final String vehicle;
  final int liters;
  final int fare;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking request')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mark_email_read_outlined,
                  size: 72, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'Request sent',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                '$vendor is reviewing your $liters L tanker request.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
              const Text('Waiting for partner acceptance'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AcceptedAndPaymentPage(
                        vendor: vendor,
                        vehicle: vehicle,
                        liters: liters,
                        fare: fare,
                      ),
                    ),
                  );
                },
                child: const Text('Simulate partner acceptance'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AcceptedAndPaymentPage extends StatefulWidget {
  const AcceptedAndPaymentPage({
    super.key,
    required this.vendor,
    required this.vehicle,
    required this.liters,
    required this.fare,
  });

  final String vendor;
  final String vehicle;
  final int liters;
  final int fare;

  @override
  State<AcceptedAndPaymentPage> createState() =>
      _AcceptedAndPaymentPageState();
}

class _AcceptedAndPaymentPageState extends State<AcceptedAndPaymentPage> {
  String _method = 'UPI';

  @override
  Widget build(BuildContext context) {
    final total = (widget.fare * 1.10).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Vendor accepted')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.celebration, color: Colors.green, size: 64),
          const SizedBox(height: 12),
          const Text(
            'Vendor accepted!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text('${widget.vendor} • ${widget.vehicle}',
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Payment',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('Tanker fare: ₹${widget.fare}'),
                  Text('Platform fee & tax (10%): ₹${total - widget.fare}'),
                  Text('Total: ₹$total',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _method,
                    items: const [
                      DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                      DropdownMenuItem(
                          value: 'Card', child: Text('Credit / Debit Card')),
                      DropdownMenuItem(
                          value: 'Net Banking', child: Text('Net Banking')),
                    ],
                    onChanged: (value) =>
                        setState(() => _method = value ?? 'UPI'),
                    decoration:
                        const InputDecoration(labelText: 'Payment method'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LiveTrackingPage(
                    vendor: widget.vendor,
                    vehicle: widget.vehicle,
                    liters: widget.liters,
                  ),
                ),
              );
            },
            child: Text('Pay ₹$total & confirm'),
          ),
        ],
      ),
    );
  }
}

class LiveTrackingPage extends StatelessWidget {
  const LiveTrackingPage({
    super.key,
    required this.vendor,
    required this.vehicle,
    required this.liters,
  });

  final String vendor;
  final String vehicle;
  final int liters;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live tanker tracking')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_shipping, size: 56, color: Colors.blue),
                  SizedBox(height: 8),
                  Text('Tanker on the way'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(vendor,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text('$vehicle • $liters L'),
          const SizedBox(height: 16),
          const ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text('Order confirmed & payment secured'),
          ),
          const ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text('Tanker filled & dispatched'),
          ),
          const ListTile(
            leading: Icon(Icons.local_shipping, color: Colors.blue),
            title: Text('On the way to destination'),
            subtitle: Text('ETA: 11 minutes'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DeliveredPage(
                    vendor: vendor,
                    liters: liters,
                  ),
                ),
              );
            },
            child: const Text('Simulate arrival'),
          ),
        ],
      ),
    );
  }
}

class DeliveredPage extends StatefulWidget {
  const DeliveredPage({super.key, required this.vendor, required this.liters});

  final String vendor;
  final int liters;

  @override
  State<DeliveredPage> createState() => _DeliveredPageState();
}

class _DeliveredPageState extends State<DeliveredPage> {
  int _rating = 5;
  bool _favorite = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery complete')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.task_alt, color: Colors.green, size: 72),
          const SizedBox(height: 12),
          const Text(
            'Water delivered successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          Text(
            '${widget.liters} L • Delivered by ${widget.vendor}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const Text('Rate your delivery',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => IconButton(
                onPressed: () => setState(() => _rating = index + 1),
                icon: Icon(
                  Icons.star,
                  color: index < _rating ? Colors.orange : Colors.grey.shade300,
                ),
              ),
            ),
          ),
          SwitchListTile(
            value: _favorite,
            onChanged: (value) => setState(() => _favorite = value),
            title: const Text('Save vendor as favorite'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class AdminControlPage extends StatefulWidget {
  const AdminControlPage({super.key});

  @override
  State<AdminControlPage> createState() => _AdminControlPageState();
}

class _AdminControlPageState extends State<AdminControlPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TankerGo Super Admin'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Overview & KYC'),
            Tab(text: 'Customers'),
            Tab(text: 'Vendors & Fleet'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _AdminOverviewPage(),
          _AdminCustomersPage(),
          _AdminVendorsPage(),
        ],
      ),
    );
  }
}

class _AdminOverviewPage extends StatefulWidget {
  const _AdminOverviewPage();

  @override
  State<_AdminOverviewPage> createState() => _AdminOverviewPageState();
}

class _AdminOverviewPageState extends State<_AdminOverviewPage> {
  final _pending = [
    ('Suresh Patil • Shree Ganesh Water Supply',
        'Aadhaar + HMV DL + MH 12 AB 4521'),
    ('Balaji Heritage Society',
        'GSTIN: 27AABCB1234F1Z5 • Lohegaon Gate No. 2'),
  ];

  void _resolve(int index, bool approved) {
    setState(() => _pending.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(approved ? 'Approved & activated' : 'Rejected')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            _MetricCard('Today’s orders', '48', '42 delivered • 6 en route'),
            _MetricCard('Active subscriptions', '19', 'Housing societies'),
            _MetricCard('Pending KYC', '4', 'Awaiting verification'),
            _MetricCard('Escrow balance', '₹1,84,500', '100% protected'),
          ],
        ),
        const SizedBox(height: 20),
        const Text('KYC verification queue',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (var i = 0; i < _pending.length; i++)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_pending[i].$1,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(_pending[i].$2,
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () => _resolve(i, false),
                        child: const Text('Reject'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _resolve(i, true),
                        child: const Text('Approve'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.title, this.value, this.subtitle);

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
              Text(subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminCustomersPage extends StatefulWidget {
  const _AdminCustomersPage();

  @override
  State<_AdminCustomersPage> createState() => _AdminCustomersPageState();
}

class _AdminCustomersPageState extends State<_AdminCustomersPage> {
  int _selected = 0;
  String _status = 'Active';
  int _credits = 66;

  final _customers = const [
    ('Balaji Heritage Society', 'Sec: Rajesh Sharma • +91 98220 44556',
        '6 Tankers/Day'),
    ('Rajesh Sharma (Individual)', 'Home Owner • +91 98765 11220',
        'On-Demand Instant'),
    ('Sunder Villa Society', 'Sec: Amit Kulkarni • +91 97660 88990',
        '4 Tankers/Day'),
  ];

  @override
  Widget build(BuildContext context) {
    final customer = _customers[_selected];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 260,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (var i = 0; i < _customers.length; i++)
                Card(
                  color: i == _selected ? Colors.blue.shade50 : null,
                  child: ListTile(
                    title: Text(_customers[i].$1),
                    subtitle: Text(_customers[i].$3),
                    onTap: () => setState(() => _selected = i),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(customer.$1,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              Text(customer.$2),
              const SizedBox(height: 12),
              Text('Status: $_status'),
              Text('Plan: ${customer.$3}'),
              Text('Credits: $_credits Tankers'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() => _status = 'Paused'),
                    child: const Text('Pause plan'),
                  ),
                  FilledButton(
                    onPressed: () => setState(() => _credits += 6),
                    child: const Text('Extend 6 tankers'),
                  ),
                  FilledButton(
                    onPressed: () => setState(() => _status = 'Suspended'),
                    child: const Text('Suspend account'),
                  ),
                  FilledButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Instant refund issued')),
                      );
                    },
                    child: const Text('Issue refund'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminVendorsPage extends StatefulWidget {
  const _AdminVendorsPage();

  @override
  State<_AdminVendorsPage> createState() => _AdminVendorsPageState();
}

class _AdminVendorsPageState extends State<_AdminVendorsPage> {
  int _selected = 0;
  int _commission = 12;
  bool _online = true;
  int _payout = 18450;

  final _vendors = const [
    ('Shree Ganesh Water Supply', 'Suresh Patil • 3 Tankers'),
    ('Om Sai Water Suppliers', 'Ram • 2 Tankers'),
    ('Pawar Tanker Services', 'Lohegaon • 1 Tanker'),
  ];

  @override
  Widget build(BuildContext context) {
    final vendor = _vendors[_selected];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 260,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (var i = 0; i < _vendors.length; i++)
                Card(
                  color: i == _selected ? Colors.blue.shade50 : null,
                  child: ListTile(
                    title: Text(_vendors[i].$1),
                    subtitle: Text(_vendors[i].$2),
                    onTap: () => setState(() => _selected = i),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(vendor.$1,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              Text(vendor.$2),
              const SizedBox(height: 16),
              Text('Commission: $_commission%'),
              Text('Pending payout: ₹$_payout'),
              Text('Status: ${_online ? 'Online' : 'Offline'}'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => setState(() => _commission = 15),
                    child: const Text('Set 15% commission'),
                  ),
                  FilledButton(
                    onPressed: () => setState(() => _payout = 0),
                    child: const Text('Release payout'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _online = !_online),
                    child: const Text('Toggle online'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

