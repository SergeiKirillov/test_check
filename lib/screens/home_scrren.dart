import 'package:flutter/material.dart';
import 'package:test_check/logging/log_viewer_screen.dart';

import '../l10n/app_localizations.dart';
import 'about_screen.dart';

enum _MenuAction { about, log }

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<_MenuAction>(
            icon: const Icon(Icons.menu),
            tooltip: l10n.menu,
            onSelected: (action) {
              switch (action) {
                case _MenuAction.about:
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                  break;
                case _MenuAction.log:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LogViewerScreen()),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<_MenuAction>(
                value: _MenuAction.about,
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(width: 12),
                    Text(l10n.about),
                  ],
                ),
              ),
              const PopupMenuDivider(),                        // визуальный разделитель
              PopupMenuItem<_MenuAction>(
                value: _MenuAction.log,
                child: Row(
                children: [
                  const Icon(Icons.list_alt, size: 20),
                  const SizedBox(width: 12),
                  Text(l10n.log),                             // добавьте ключ локализации
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.quiz,
                size: 96,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.welcomeMessage,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
