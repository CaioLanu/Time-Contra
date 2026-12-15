import 'package:flutter/material.dart';

class AccountHeader extends StatelessWidget {
  const AccountHeader({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.onSignOut,
  });

  final String name;
  final Future<String?> avatarUrl;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: FutureBuilder(
        future: avatarUrl,
        builder: (context, snapshot) {
          final url = snapshot.data;
          final initial = name.characters.first.toUpperCase();
          return CircleAvatar(
            foregroundImage: url == null ? null : NetworkImage(url),
            child: Text(initial),
          );
        },
      ),
      title: Text(name),
      trailing: TextButton(onPressed: onSignOut, child: const Text('Sair')),
    );
  }
}
