import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search books, notes, highlights...',
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() {}),
        ),
      ),
      body: _searchController.text.trim().isEmpty
          ? const Center(child: Text('Start typing to search globally.'))
          : const Center(child: Text('Global search is not fully implemented yet.')),
    );
  }
}
