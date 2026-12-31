import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';

class UserDirectoryScreen extends StatefulWidget {
  const UserDirectoryScreen({super.key, required this.authService});
  final AuthService authService;

  @override
  State<UserDirectoryScreen> createState() => _UserDirectoryScreenState();
}

class _UserDirectoryScreenState extends State<UserDirectoryScreen> {
  final _search = TextEditingController();
  List<AppUser> _users = const [];
  String _roleFilter = 'all';
  String _statusFilter = 'all';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _search.addListener(() => setState(() {}));
  }

  Future<void> _loadUsers() async {
    if (widget.authService.firebaseReady) {
      final snapshot = await FirebaseFirestore.instance.collection('users').get();
      _users = snapshot.docs.map((doc) {
        final data = doc.data();
        return AppUser(id: doc.id, name: data['name'] ?? 'Unnamed user', email: data['email'] ?? '', role: UserRole.values.firstWhere((r) => r.name == data['role'], orElse: () => UserRole.customer), status: data['accountStatus'] == 'disabled' ? AccountStatus.disabled : AccountStatus.active, registrationDate: (data['registrationDate'] as Timestamp?)?.toDate());
      }).toList();
    } else {
      _users = const [
        AppUser(id: 'customer-1', name: 'Demo Customer', email: 'customer@airvault.demo', role: UserRole.customer),
        AppUser(id: 'warehouse-1', name: 'Warehouse Staff', email: 'warehouse@airvault.demo', role: UserRole.warehouseStaff),
      ];
    }
    if (mounted) setState(() => _loading = false);
  }

  List<AppUser> get _filtered => _users.where((user) {
        final query = _search.text.toLowerCase();
        return (query.isEmpty || user.name.toLowerCase().contains(query) || user.email.toLowerCase().contains(query)) &&
            (_roleFilter == 'all' || user.role.name == _roleFilter) &&
            (_statusFilter == 'all' || user.status.name == _statusFilter);
      }).toList();

  Future<void> _setStatus(AppUser user, AccountStatus status) async {
    if (widget.authService.firebaseReady) {
      await FirebaseFirestore.instance.collection('users').doc(user.id).update({'accountStatus': status.name});
    }
    setState(() => _users = _users.map((item) => item.id == user.id ? AppUser(id: item.id, name: item.name, email: item.email, role: item.role, status: status, registrationDate: item.registrationDate) : item).toList());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Customer & Staff Directory')),
        floatingActionButton: FloatingActionButton.extended(onPressed: _showOnboarding, icon: const Icon(Icons.person_add), label: const Text('Onboard staff')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(onRefresh: _loadUsers, child: ListView(padding: const EdgeInsets.all(16), children: [
                TextField(controller: _search, decoration: const InputDecoration(labelText: 'Search users', prefixIcon: Icon(Icons.search), border: OutlineInputBorder())),
                const SizedBox(height: 12),
                Row(children: [Expanded(child: _filter('Role', _roleFilter, ['all', 'customer', 'warehouseStaff'], (value) => setState(() => _roleFilter = value))), const SizedBox(width: 12), Expanded(child: _filter('Status', _statusFilter, ['all', 'active', 'disabled'], (value) => setState(() => _statusFilter = value)))]),
                const SizedBox(height: 16),
                if (_filtered.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No users match these filters.'))),
                ..._filtered.map((user) => Card(child: ListTile(leading: CircleAvatar(child: Icon(user.role == UserRole.customer ? Icons.person : Icons.inventory_2)), title: Text(user.name), subtitle: Text('${user.email}\n${user.role.name} • ${user.status.name}'), isThreeLine: true, trailing: Switch(value: user.status == AccountStatus.active, onChanged: (active) => _setStatus(user, active ? AccountStatus.active : AccountStatus.disabled)), onTap: () => _showDetails(user))))
              ])),
      );

  Widget _filter(String label, String value, List<String> options, ValueChanged<String> onChanged) => DropdownButtonFormField<String>(value: value, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()), items: options.map((item) => DropdownMenuItem(value: item, child: Text(item == 'all' ? 'All' : item))).toList(), onChanged: (value) { if (value != null) onChanged(value); });

  void _showDetails(AppUser user) => showDialog<void>(context: context, builder: (_) => AlertDialog(title: Text(user.name), content: Text('Email: ${user.email}\nRole: ${user.role.name}\nStatus: ${user.status.name}\nRegistered: ${user.registrationDate?.toLocal() ?? 'Not available'}'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))]));

  void _showOnboarding() {
    final email = TextEditingController();
    showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Onboard warehouse staff'),
      content: TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Existing account email', hintText: 'staff@example.com')),
      actions: [TextButton(onPressed: () async {
        try {
          await widget.authService.onboardWarehouseStaff(email.text);
          if (!dialogContext.mounted) return;
          Navigator.pop(dialogContext);
          await _loadUsers();
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account onboarded as warehouse staff.')));
        } on AuthException catch (error) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
        }
      }, child: const Text('Assign staff role'))],
    ));
  }
}
