import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/dev_auth_state.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../auth/domain/auth_repository.dart';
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

  Future<void> _signOut(AuthRepository auth) async {
    if (SupabaseConfig.devBypassAuth) {
      DevAuthState.reset();
    }
    await auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authRepositoryProvider);
    final phone = SupabaseConfig.devBypassAuth
        ? null
        : ref.watch(supabaseClientProvider).auth.currentUser?.phone;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TankerGo'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Switch app',
            onSelected: (value) {
              if (value == 'admin') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminControlPage()),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'customer', child: Text('Customer app')),
              PopupMenuItem(value: 'admin', child: Text('Super Admin')),
            ],
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _signOut(auth),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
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
  final _name = TextEditingController();
  final _address = TextEditingController(text: 'Balaji Heritage, Lohegaon');
  final _pincode = TextEditingController(text: '411047');

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _pincode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Complete your profile',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text('Add your delivery details to continue'),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _address,
            decoration: const InputDecoration(labelText: 'Delivery address'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pincode,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pincode'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (_name.text.trim().isEmpty ||
                  _address.text.trim().isEmpty ||
                  _pincode.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please complete all fields')),
                );
                return;
              }
              widget.onComplete();
            },
            child: const Text('Save and continue'),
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.phone == null
                ? 'Welcome to TankerGo'
                : 'Welcome, ${widget.phone}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text('Balaji Heritage, Lohegaon • 411047'),
          const SizedBox(height: 24),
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
                  Wrap(
                    spacing: 8,
                    children: [5000, 10000, 20000].map((liters) {
                      final selected = liters == _liters;
                      return ChoiceChip(
                        selected: selected,
                        label: Text('$liters L'),
                        onSelected: (_) =>
                            setState(() => _liters = liters),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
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
                    child: const Text('Find tankers'),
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

