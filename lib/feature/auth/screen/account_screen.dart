import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? const <String, dynamic>{};
    final name = metadata['name'] as String?;
    final phoneNumber = metadata['phoneNumber'] as String?;
    final displayName = name?.trim().isNotEmpty == true
        ? name!.trim()
        : 'Account';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        backgroundColor: Colors.orange[200],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: Colors.orange[200],
            child: Text(
              displayName.substring(0, 1).toUpperCase(),
              style: const TextStyle(fontSize: 32, color: Colors.black),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 32),
          _AccountDetail(
            icon: Icons.email_outlined,
            label: 'Email',
            value: user?.email ?? 'Not available',
          ),
          if (phoneNumber?.trim().isNotEmpty == true) ...[
            const Divider(height: 32),
            _AccountDetail(
              icon: Icons.phone_outlined,
              label: 'Phone number',
              value: phoneNumber!.trim(),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccountDetail extends StatelessWidget {
  const _AccountDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
