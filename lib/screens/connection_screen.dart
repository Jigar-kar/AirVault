import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_config.dart';

class ConnectionScreen extends StatelessWidget {
  const ConnectionScreen({super.key});

  String get address => '${AppConfig.apiBaseUrl}${AppConfig.healthPath}';

  Future<void> _copy(BuildContext context) async {
    var message = 'Service address copied';
    try {
      await Clipboard.setData(ClipboardData(text: address));
    } on PlatformException {
      message = 'Select the address to copy it manually.';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Connection details')),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.link),
                  minVerticalPadding: 20,
                  title: const Text('Service address'),
                  subtitle: SelectableText(address),
                  trailing: IconButton(
                    tooltip: 'Copy service address',
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () => _copy(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
