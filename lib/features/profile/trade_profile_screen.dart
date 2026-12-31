import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/trade_profile.dart';
import '../../services/auth_service.dart';

class TradeProfileScreen extends StatefulWidget {
  const TradeProfileScreen({super.key, required this.authService});
  final AuthService authService;
  @override State<TradeProfileScreen> createState() => _TradeProfileScreenState();
}

class _TradeProfileScreenState extends State<TradeProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _company = TextEditingController(), _abn = TextEditingController(), _licence = TextEditingController(), _address = TextEditingController();
  bool _loading = false;
  TradeProfile get _profile => TradeProfile(companyName: _company.text, abn: _abn.text, refrigerationLicence: _licence.text, workshopAddress: _address.text);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    if (!widget.authService.firebaseReady || widget.authService.currentUser == null) return;
    final doc = await FirebaseFirestore.instance.collection('tradeProfiles').doc(widget.authService.currentUser!.id).get();
    final data = doc.data();
    if (data == null || !mounted) return;
    setState(() { _company.text = data['companyName'] ?? ''; _abn.text = data['abn'] ?? ''; _licence.text = data['refrigerationLicence'] ?? ''; _address.text = data['workshopAddress'] ?? ''; });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || widget.authService.currentUser == null) return;
    setState(() => _loading = true);
    try {
      if (widget.authService.firebaseReady) await FirebaseFirestore.instance.collection('tradeProfiles').doc(widget.authService.currentUser!.id).set({'companyName': _company.text.trim(), 'abn': _abn.text.replaceAll(' ', ''), 'refrigerationLicence': _licence.text.trim(), 'workshopAddress': _address.text.trim(), 'updatedAt': FieldValue.serverTimestamp()});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trade profile saved.')));
    } on FirebaseException catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message ?? 'Unable to save trade profile.'))); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) { final profile = _profile; return Scaffold(appBar: AppBar(title: const Text('Trade Profile')), body: Form(key: _formKey, onChanged: () => setState(() {}), child: ListView(padding: const EdgeInsets.all(20), children: [LinearProgressIndicator(value: profile.completedFields / 4), const SizedBox(height: 8), Text('${profile.completedFields}/4 fields complete', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 20), _field(_company, 'Company name'), const SizedBox(height: 14), _field(_abn, 'ABN', keyboard: TextInputType.number, validator: (value) { final digits = value?.replaceAll(' ', '') ?? ''; return RegExp(r'^\d{11}$').hasMatch(digits) ? null : 'ABN must contain exactly 11 digits'; }), const SizedBox(height: 14), _field(_licence, 'Refrigeration licence'), const SizedBox(height: 14), _field(_address, 'Workshop address', lines: 3), const SizedBox(height: 24), FilledButton.icon(onPressed: _loading ? null : _save, icon: const Icon(Icons.save), label: Text(_loading ? 'Saving...' : 'Save trade profile'))]))); }

  Widget _field(TextEditingController controller, String label, {TextInputType? keyboard, int lines = 1, String? Function(String?)? validator}) => TextFormField(controller: controller, keyboardType: keyboard, maxLines: lines, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()), validator: validator ?? (value) => value == null || value.trim().isEmpty ? '$label is required' : null);
}
