import '../core/airvault_brand.dart';
import '../core/app_theme.dart';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../navigation/app_routes.dart';

enum _Section {
  customers(Icons.groups_outlined, 'Customers', 'Customer directory'),
  orders(Icons.receipt_long_outlined, 'All orders', 'Order management'),
  catalog(Icons.category_outlined, 'Parts catalog', 'Browse HVAC spares'),
  purchases(Icons.shopping_bag_outlined, 'My orders', 'Track your purchases'),
  stock(Icons.inventory_2_outlined, 'Inventory', 'Check stock levels'),
  dispatch(Icons.local_shipping_outlined, 'Dispatch queue', 'Review shipments');

  const _Section(this.icon, this.title, this.description);
  final IconData icon;
  final String title;
  final String description;
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.services,
  });
  final UserProfile user;
  final Widget Function() services;

  List<_Section> get _sections => switch (user.role) {
    UserRole.admin => const [_Section.customers, _Section.orders],
    UserRole.customer => const [_Section.catalog, _Section.purchases],
    UserRole.warehouse => const [_Section.stock, _Section.dispatch],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigator = Navigator.of(context);
    void open(Widget page) {
      navigator.push(MaterialPageRoute(builder: (_) => page));
    }

    void showSection(_Section section) {
      open(
        Scaffold(
          appBar: AppBar(title: Text(section.title)),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(section.icon, size: 32),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      section.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This section is not available yet.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () => navigator.pop(),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back to dashboard'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    void profile() => open(_ProfileScreen(user: user));
    void logout() => navigator.pushNamed(AppRoutes.logout);
    Widget menuItem(IconData icon, String title, VoidCallback action) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          onTap: () {
            navigator.pop();
            action();
          },
        );
    return Scaffold(
      appBar: AppBar(
        title: const Wordmark(),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              Container(
                color: AppTheme.steel,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Wordmark(inverse: true),
                    const SizedBox(height: 28),
                    Text(
                      user.name,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(color: Color(0xFFD8D6EF)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.dashboard_outlined),
                title: const Text('Dashboard'),
                selected: true,
                onTap: () => navigator.pop(),
              ),
              for (final section in _sections)
                menuItem(
                  section.icon,
                  section.title,
                  () => showSection(section),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                child: Divider(),
              ),
              menuItem(Icons.person_outline, 'My profile', profile),
              menuItem(
                Icons.monitor_heart_outlined,
                'Service status',
                () => open(services()),
              ),
              menuItem(Icons.logout, 'Log out', logout),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: LayoutBuilder(
              builder: (context, box) {
                final wide =
                    box.maxWidth >= 880 &&
                    MediaQuery.textScalerOf(context).scale(16) < 22;
                final identity = Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: FanPanel(
                          '${user.role.label} dashboard',
                          tall: wide,
                        ),
                      ),
                      ListTile(
                        minVerticalPadding: 16,
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFECEBFF),
                          foregroundColor: AppTheme.steel,
                          child: Text(user.name.characters.first.toUpperCase()),
                        ),
                        title: Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: const Text('My profile'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: profile,
                      ),
                    ],
                  ),
                );
                Widget row(
                  IconData icon,
                  String title,
                  String hint,
                  VoidCallback onTap,
                ) => ListTile(
                  minVerticalPadding: 18,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, size: 24, color: AppTheme.indigo),
                  ),
                  title: Text(title, style: theme.textTheme.titleMedium),
                  subtitle: Text(hint),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: onTap,
                );
                final actions = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Quick access', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        children: [
                          for (final section in _sections) ...[
                            if (section != _sections.first)
                              const Divider(indent: 76, endIndent: 20),
                            row(
                              section.icon,
                              section.title,
                              section.description,
                              () => showSection(section),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: row(
                        Icons.monitor_heart_outlined,
                        'Service status',
                        'Check API connectivity',
                        () => open(services()),
                      ),
                    ),
                  ],
                );
                return ListView(
                  padding: EdgeInsets.all(
                    wide
                        ? 32
                        : box.maxWidth < 380
                        ? 16
                        : 20,
                  ),
                  children: [
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 4, child: identity),
                          const SizedBox(width: 32),
                          Expanded(flex: 6, child: actions),
                        ],
                      )
                    else ...[
                      identity,
                      const SizedBox(height: 28),
                      actions,
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen({required this.user});
  final UserProfile user;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget detail(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.muted, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                if (label == 'Email')
                  SelectableText(value, style: theme.textTheme.titleMedium)
                else
                  Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ColoredBox(
                        color: AppTheme.steel,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: AppTheme.signal,
                                foregroundColor: AppTheme.steel,
                                child: Text(
                                  user.name.characters.first.toUpperCase(),
                                  style: theme.textTheme.titleLarge,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Full name',
                                      style: TextStyle(
                                        color: Color(0xFFD8D6EF),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      user.name,
                                      style: theme.textTheme.titleLarge!
                                          .copyWith(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      detail(Icons.mail_outline, 'Email', user.email),
                      const Divider(indent: 56, endIndent: 20),
                      detail(
                        Icons.badge_outlined,
                        'Account role',
                        user.role.label,
                      ),
                      const Divider(indent: 56, endIndent: 20),
                      detail(
                        Icons.verified_user_outlined,
                        'Account status',
                        user.status == 'active' ? 'Active' : user.status,
                      ),
                      if (user.registeredAt != null) ...[
                        const Divider(indent: 56, endIndent: 20),
                        detail(
                          Icons.calendar_today_outlined,
                          'Registered',
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(user.registeredAt!.toLocal()),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.logout),
                  icon: const Icon(Icons.logout),
                  label: const Text('Log out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
