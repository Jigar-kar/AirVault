import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user, required this.authService});
  final AppUser user;
  final AuthService authService;
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _contact = TextEditingController(text: widget.user.contactInformation);
  bool _saving = false;

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await widget.authService.updateProfile(name: _name.text, phone: _phone.text, contactInformation: _contact.text);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully.')));
    } on AuthException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('My Profile')), body: ListView(padding: const EdgeInsets.all(20), children: [
    TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
    const SizedBox(height: 14), TextFormField(initialValue: widget.user.email, readOnly: true, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email), border: OutlineInputBorder())),
    const SizedBox(height: 14), TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
    const SizedBox(height: 14), TextFormField(controller: _contact, maxLines: 3, decoration: const InputDecoration(labelText: 'Contact information', hintText: 'Address or preferred contact details', prefixIcon: Icon(Icons.contact_page), border: OutlineInputBorder())),
    const SizedBox(height: 14), TextFormField(initialValue: widget.user.role.name, readOnly: true, decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.badge), border: OutlineInputBorder())),
    const SizedBox(height: 14), TextFormField(initialValue: widget.user.status.name, readOnly: true, decoration: const InputDecoration(labelText: 'Account status', prefixIcon: Icon(Icons.verified_user), border: OutlineInputBorder())),
    const SizedBox(height: 24), FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save), label: Text(_saving ? 'Saving...' : 'Save changes')),
  ]));
}
