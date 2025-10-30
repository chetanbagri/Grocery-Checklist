import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'item_repository.dart';
import 'item.dart';
import 'item_dialog.dart';
import 'today_notifier.dart';

class CatalogScreen extends StatefulWidget {
  final ItemRepository repo;
  final TodayNotifier today;
  const CatalogScreen({super.key, required this.repo, required this.today});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late List<Item> _items;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => setState(() => _items = widget.repo.getAll().toList());

  List<Item> get _filtered => _q.isEmpty
      ? _items
      : _items.where((i) => i.name.toLowerCase().contains(_q.toLowerCase())).toList();

  Future<void> _open({Item? edit}) async {
    final res = await showDialog<ItemAction>(
      context: context,
      builder: (_) => ItemDialog(existing: edit, repo: widget.repo),
    );
    if (res == ItemAction.modified) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalog')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search'),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final it = _filtered[i];
                return Card(
                  child: ExpansionTile(
                    leading: _thumb(it.imagePath),
                    title: Text(it.name),
                    subtitle: Text('Qty ${it.quantity} • ${_freqLabel(it)}'),
                    trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => _open(edit: it)),
                    children: [
                      if (it.imagePath.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: _bigImage(it.imagePath),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _open(), child: const Icon(Icons.add)),
    );
  }

  // ---------- helpers -------------------------------------------------------

  String _freqLabel(Item i) => switch (i.frequency) {
    0  => 'Once',
    1  => 'Daily',
    7  => 'Weekly',
    14 => 'Bi‑weekly',
    30 => 'Monthly',
    _  => '${i.frequency}d'
  };

  Widget _thumb(String src) {
    if (src.isEmpty) return const Icon(Icons.image_not_supported);
    return kIsWeb
        ? Image.network(src, width: 40, height: 40, fit: BoxFit.cover)
        : Image.file(File(src), width: 40, height: 40, fit: BoxFit.cover);
  }

  Widget _bigImage(String src) {
    return kIsWeb
        ? Image.network(src, height: 120)
        : Image.file(File(src), height: 120);
  }
}
