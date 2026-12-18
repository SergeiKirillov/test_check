import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'log_database.dart';
import 'log_entry.dart';

class LogViewerScreen extends StatefulWidget {
  const LogViewerScreen({super.key});

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  final _db = LogDatabase();

  List<LogEntry> _logs = [];
  final Set<int> _selectedIds = {};

  LogLevel? _filterLevel;
  String? _filterCategory;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _loading = true);
    _logs = await _db.getLogs(level: _filterLevel, category: _filterCategory);
    setState(() => _loading = false);
  }

  Future<void> _exportSelected() async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы одну запись')),
      );
      return;
    }

    final selectedLogs = _logs
        .where((log) => _selectedIds.contains(log.id))
        .toList();

    final jsonString = const JsonEncoder.withIndent(' ')
        .convert(selectedLogs.map((e) => e.toJson()).toList());

    //Сохраняем во временную директорию(можно заменить на Documents)
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/testcheck_logs_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await file.writeAsString(jsonString);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Экспортировано ${selectedLogs.length} записей в ${file.path}',
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Журнал событий'),
        actions: [
          if (_selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Экспорт выбранных в JSON',
              onPressed: _exportSelected,
            ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(child: _buildLogList()),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          //Фильтр по уровню
          DropdownButton(
            value: _filterLevel,
            hint: const Text('Уровень'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Всё')),
              ...LogLevel.values.map(
                (l) => DropdownMenuItem(
                  value: l,
                  child: Text(l.name.toUpperCase()),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() => _filterLevel = value);
              _loadLogs();
            },
          ),
          const SizedBox(width: 16),
          //Фильтр по категории (упрощенно - тестовое поле)
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Категория',
                isDense: true,
              ),
              onSubmitted: (value) {
                setState(
                  () => _filterCategory = value.trim().isEmpty
                      ? null
                      : value.trim(),
                );
                _loadLogs();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_logs.isEmpty) {
      return const Center(child: Text('Записей не найдено'));
    }

    return ListView.builder(
      itemCount: _logs.length,
      itemBuilder: (context, index) {
        final log = _logs[index];
        final selected = _selectedIds.contains(log.id);

        return ListTile(
          leading: Checkbox(
            value: selected,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  _selectedIds.add(log.id!);
                } else {
                  _selectedIds.remove(log.id);
                }
              });
            },
          ),
          title: Text(log.message),
          subtitle: Text(
            '${log.date.toLocal()} • ${log.level.name.toUpperCase()} • ${log.category}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: log.details != null && log.details!.isNotEmpty
              ? const Icon(Icons.info_outline, size: 18)
              : null,
          onTap: () {
            if (log.details != null && log.details!.isNotEmpty) {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Детали'),
                  content: Text(log.details!),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Закрыть'),
                    ),
                  ],
                ),
              );
            }
          },
        );
      },
    );
  }
}
