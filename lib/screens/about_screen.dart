import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/app_localizations.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';
  String _buildNumber = '';
  String _buildDate = '';
  String _buildTime = '';

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();

    String buildDate = '';
    String buildTime = '';

    try {
      final jsonStr = await rootBundle.loadString('assets/build_info.json');
      final data = json.decode(jsonStr);
      buildDate = data['buildDate'] ?? '';
      buildTime = data['buildTime'] ?? '';
    } catch (_) {
      buildDate = '-';
      buildTime = '-';
    }

    if (mounted) {
      setState(() {
        _version = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
        _buildDate = buildDate;
        _buildTime = buildTime;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutScreenTitle)),

      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(label: l10n.version, value: _version),
            const SizedBox(height: 16),
            _InfoRow(label: l10n.build, value: _buildNumber),
            const SizedBox(height: 16),
            _InfoRow(label: l10n.buildDate, value: _buildDate),
            const SizedBox(height: 16),
            _InfoRow(label: l10n.buildTime, value: _buildTime),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Text(value),
      ],
    );
  }
}
