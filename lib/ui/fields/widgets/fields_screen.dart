import 'package:flutter/material.dart';

import '../../core/ui/account_header.dart';
import '../view_models/fields_view_model.dart';

class FieldsScreen extends StatefulWidget {
  const FieldsScreen({super.key, required this.viewModel});

  final FieldsViewModel viewModel;

  @override
  State<FieldsScreen> createState() => _FieldsScreenState();
}

class _FieldsScreenState extends State<FieldsScreen> {
  late final Future<String?> _avatarUrl = widget.viewModel.avatarUrl();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus campos')),
      body: AccountHeader(
        name: widget.viewModel.managerName(),
        avatarUrl: _avatarUrl,
        onSignOut: widget.viewModel.signOut,
      ),
    );
  }
}
