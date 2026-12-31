import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../admin/user_directory_screen.dart';
import '../auth/auth_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/trade_profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.user, required this.authService});
  final AppUser user; final AuthService authService;
  String get title => switch (user.role) { UserRole.admin => 'Admin Dashboard', UserRole.customer => 'Customer Dashboard', UserRole.warehouseStaff => 'Warehouse Dashboard' };
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)), drawer: Drawer(child: ListView(children: [UserAccountsDrawerHeader(accountName: Text(user.name), accountEmail: Text(user.email), currentAccountPicture: const CircleAvatar(child: Icon(Icons.person))), ListTile(leading: const Icon(Icons.dashboard), title: const Text('Dashboard'), onTap: () => Navigator.pop(context)), ..._roleMenus(context), ListTile(leading: const Icon(Icons.person), title: const Text('Profile'), onTap: () { Navigator.pop(context); _showProfile(context); }), const Divider(), ListTile(leading: const Icon(Icons.logout), title: const Text('Log out'), onTap: () async { await authService.signOut(); if (context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => AuthScreen(authService: authService)), (_) => false); })])),
    body: user.role == UserRole.admin ? const AdminCounts() : Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(user.role == UserRole.customer ? Icons.shopping_bag : Icons.inventory_2, size: 72), const SizedBox(height: 20), Text('Welcome, ${user.name}', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 8), Text('${user.role.name} account', style: Theme.of(context).textTheme.bodyLarge), const SizedBox(height: 24), Text(_message, textAlign: TextAlign.center)]))),
  );
  String get _message => switch (user.role) { UserRole.admin => 'Manage users, catalog, orders and account access from the admin workspace.', UserRole.customer => 'Browse HVAC spares, place orders and track your dispatches.', UserRole.warehouseStaff => 'Review fulfilment tasks, inventory and dispatch readiness.' };

  List<Widget> _roleMenus(BuildContext context) => switch (user.role) {
    UserRole.admin => [ListTile(leading: const Icon(Icons.people), title: const Text('Manage users'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserDirectoryScreen(authService: authService)))), const ListTile(leading: Icon(Icons.inventory), title: Text('Catalog'))],
    UserRole.customer => [ListTile(leading: const Icon(Icons.business), title: const Text('Trade profile'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TradeProfileScreen(authService: authService)))), const ListTile(leading: Icon(Icons.shopping_cart), title: Text('My orders')), const ListTile(leading: Icon(Icons.local_shipping), title: Text('Track dispatch'))],
    UserRole.warehouseStaff => [ListTile(leading: const Icon(Icons.business), title: const Text('Trade profile'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TradeProfileScreen(authService: authService)))), const ListTile(leading: Icon(Icons.assignment), title: Text('Fulfilment tasks')), const ListTile(leading: Icon(Icons.inventory_2), title: Text('Inventory'))],
  };

  void _showProfile(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(user: user, authService: authService)));
}

class AdminCounts extends StatefulWidget {
  const AdminCounts({super.key});
  @override State<AdminCounts> createState() => _AdminCountsState();
}

class _AdminCountsState extends State<AdminCounts> {
  late Future<Map<String, int>> _counts = _load();

  Future<Map<String, int>> _load() async {
    final users = FirebaseFirestore.instance.collection('users').where('accountStatus', isEqualTo: 'active');
    final results = await Future.wait([
      users.where('role', isEqualTo: 'customer').count().get(),
      users.where('role', isEqualTo: 'warehouseStaff').count().get(),
    ]);
    return {
      'customers': results[0].count ?? 0,
      'staff': results[1].count ?? 0,
    };
  }

  void _refresh() => setState(() => _counts = _load());

  @override
  Widget build(BuildContext context) => RefreshIndicator(onRefresh: () async { _refresh(); await _counts; }, child: ListView(padding: const EdgeInsets.all(24), children: [Text('Welcome to AirVault Admin', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 8), const Text('Active account overview'), const SizedBox(height: 24), FutureBuilder<Map<String, int>>(future: _counts, builder: (context, snapshot) { if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())); if (snapshot.hasError) return Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [const Icon(Icons.error_outline, size: 40), const SizedBox(height: 8), const Text('Unable to load dashboard counts.'), TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Try again'))]))); final data = snapshot.data ?? const {'customers': 0, 'staff': 0}; if (data['customers'] == 0 && data['staff'] == 0) return Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Icon(Icons.people_outline, size: 48), const SizedBox(height: 8), const Text('No active customers or staff yet.')]))); return Row(children: [_countCard(context, 'Active customers', data['customers']!, Icons.people), const SizedBox(width: 12), _countCard(context, 'Active staff', data['staff']!, Icons.badge)]); })]));

  Widget _countCard(BuildContext context, String label, int count, IconData icon) => Expanded(child: Semantics(label: '$label: $count', readOnly: true, child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 32, semanticLabel: label), const SizedBox(height: 12), Text('$count', style: Theme.of(context).textTheme.headlineMedium), Text(label)])))));
}
