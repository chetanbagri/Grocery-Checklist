import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'today_notifier.dart';
import 'item.dart';

class TodayScreen extends StatelessWidget {
  final TodayNotifier notifier;
  const TodayScreen({super.key, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: ValueListenableBuilder<List<Item>>(
        valueListenable: notifier,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return const Center(child: Text('No items scheduled for today.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (ctx, idx) {
              final it = items[idx];
              return Card(
                child: ExpansionTile(
                  leading: Checkbox(
                    value: it.bought,
                    onChanged: (_) => notifier.toggleBought(it),
                  ),
                  title: Text(it.name,
                      style: it.bought
                          ? const TextStyle(decoration: TextDecoration.lineThrough)
                          : null),
                  subtitle: Text('Qty: ${it.quantity}'),
                  children: [
                    if (it.imagePath.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('No image'),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: _buildImage(it.imagePath),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildImage(String src) {
    return kIsWeb
        ? Image.network(src, height: 120)
        : Image.file(File(src), height: 120);
  }
}
