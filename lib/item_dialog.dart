import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'item.dart';
import 'item_repository.dart';

enum ItemAction { modified }

class ItemDialog extends StatefulWidget {
  final Item? existing;
  final ItemRepository repo;
  const ItemDialog({super.key, this.existing, required this.repo});

  @override
  State<ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<ItemDialog> {
  late final TextEditingController _name;
  late final TextEditingController _qty;
  int _weekday = DateTime.now().weekday;   // 1‑7
  int _freq = 0;                           // 0 once, 1 daily, 7 weekly, 14, 30…
  String _imagePath = '';
  bool get _edit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _qty  = TextEditingController(text: (e?.quantity ?? 1).toString());
    _weekday   = e?.weekday    ?? _weekday;
    _freq      = e?.frequency  ?? 0;
    _imagePath = e?.imagePath  ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;

    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      _imagePath = 'data:${file.mimeType};base64,${base64Encode(bytes)}';
    } else {
      _imagePath = file.path;
    }
    setState(() {});
  }

  DateTime _nextDateForWeekday(int weekday) {
    var d = DateTime.now();
    d = DateTime(d.year, d.month, d.day);
    while (d.weekday != weekday) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  void _save() {
    final qty = int.tryParse(_qty.text) ?? 1;
    if (_edit) {
      final i = widget.existing!;
      i
        ..name       = _name.text
        ..quantity   = qty
        ..frequency  = _freq
        ..weekday    = _weekday
        ..imagePath  = _imagePath;
      widget.repo.update(i);
    } else {
      widget.repo.add(Item(
        id: 0,
        name: _name.text,
        quantity: qty,
        frequency: _freq,
        weekday: _weekday,
        imagePath: _imagePath,
        startDate: _nextDateForWeekday(_weekday),
      ));
    }
    Navigator.pop(context, ItemAction.modified);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete item?'),
        content: const Text('Are you sure you want to remove this item?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true),  child: const Text('Yes')),
        ],
      ),
    );
    if (ok == true) {
      widget.repo.delete(widget.existing!);
      Navigator.pop(context, ItemAction.modified);
    }
  }

  Widget _thumb() {
    if (_imagePath.isEmpty) return const Icon(Icons.image_not_supported, size: 40);
    return kIsWeb
        ? Image.network(_imagePath, width: 40, height: 40, fit: BoxFit.cover)
        : Image.file(File(_imagePath), width: 40, height: 40, fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_edit ? 'Edit Item' : 'Add Item'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
            TextField(
              controller: _qty,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            DropdownButton<int>(
              value: _weekday,
              items: List.generate(7, (i) => DropdownMenuItem(value: i + 1, child: Text(['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][i]))),
              onChanged: (v) => setState(() => _weekday = v!),
            ),
            DropdownButton<int>(
              value: _freq,
              items: const [
                DropdownMenuItem(value: 0,  child: Text('Once')),
                DropdownMenuItem(value: 1,  child: Text('Daily')),
                DropdownMenuItem(value: 7,  child: Text('Weekly')),
                DropdownMenuItem(value: 14, child: Text('Bi‑weekly')),
                DropdownMenuItem(value: 30, child: Text('Monthly')),
              ],
              onChanged: (v) => setState(() => _freq = v!),
            ),
            const SizedBox(height: 10),
            Row(children: [
              _thumb(),
              const SizedBox(width: 16),
              TextButton(onPressed: _pickImage, child: const Text('Choose Image (Optional)')),
            ]),
          ],
        ),
      ),
      actions: [
        if (_edit)
          TextButton(
            style: TextButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: _delete,
            child: const Text('Delete'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
