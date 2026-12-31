import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../auth/auth_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.user, required this.authService});
  final AppUser user; final AuthService authService;
  String get title => switch (user.role) { UserRole.admin => 'Admin Dashboard', UserRole.customer => 'Customer Dashboard', UserRole.warehouseStaff => 'Warehouse Dashboard' };
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)), drawer: Drawer(child: ListView(children: [UserAccountsDrawerHeader(accountName: Text(user.name), accountEmail: Text(user.email), currentAccountPicture: const CircleAvatar(child: Icon(Icons.person))), ListTile(leading: const Icon(Icons.dashboard), title: const Text('Dashboard'), onTap: () => Navigator.pop(context)), ..._roleMenus(context), ListTile(leading: const Icon(Icons.person), title: const Text('Profile'), onTap: () { Navigator.pop(context); _showProfile(context); }), const Divider(), ListTile(leading: const Icon(Icons.logout), title: const Text('Log out'), onTap: () async { await authService.signOut(); if (context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => AuthScreen(authService: authService)), (_) => false); })])),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(user.role == UserRole.admin ? Icons.admin_panel_settings : user.role == UserRole.customer ? Icons.shopping_bag : Icons.inventory_2, size: 72), const SizedBox(height: 20), Text('Welcome, ${user.name}', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 8), Text('${user.role.name} account', style: Theme.of(context).textTheme.bodyLarge), const SizedBox(height: 24), Text(_message, textAlign: TextAlign.center)]))),
  );
  String get _message => switch (user.role) { UserRole.admin => 'Manage users, catalog, orders and account access from the admin workspace.', UserRole.customer => 'Browse HVAC spares, place orders and track your dispatches.', UserRole.warehouseStaff => 'Review fulfilment tasks, inventory and dispatch readiness.' };

  List<Widget> _roleMenus(BuildContext context) => switch (user.role) {
    UserRole.admin => [const ListTile(leading: Icon(Icons.people), title: Text('Manage users')), const ListTile(leading: Icon(Icons.inventory), title: Text('Catalog'))],
    UserRole.customer => [const ListTile(leading: Icon(Icons.shopping_cart), title: Text('My orders')), const ListTile(leading: Icon(Icons.local_shipping), title: Text('Track dispatch'))],
    UserRole.warehouseStaff => [const ListTile(leading: Icon(Icons.assignment), title: Text('Fulfilment tasks')), const ListTile(leading: Icon(Icons.inventory_2), title: Text('Inventory'))],
  };

  void _showProfile(BuildContext context) => showDialog<void>(context: context, builder: (_) => AlertDialog(title: const Text('Profile'), content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Name: ${user.name}'), const SizedBox(height: 8), Text('Email: ${user.email}'), const SizedBox(height: 8), Text('Role: ${user.role.name}')]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))]));
}
