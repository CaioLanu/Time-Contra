import 'package:flutter/material.dart';

import '../../core/ui/account_header.dart';
import '../view_models/search_view_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.viewModel});

  final SearchViewModel viewModel;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final Future<String?> _avatarUrl = widget.viewModel.avatarUrl();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar campos')),
      body: AccountHeader(
        name: widget.viewModel.renterName(),
        avatarUrl: _avatarUrl,
        onSignOut: widget.viewModel.signOut,
      ),
    );
  }
}
