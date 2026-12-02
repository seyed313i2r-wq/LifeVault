// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import 'categories_screen.dart';
import 'dashboard_screen.dart';
import 'import_document_sheet.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;
  String? _libraryCategoryFilter;

  void _openImportSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ImportDocumentSheet(
        initialCategoryId: _libraryCategoryFilter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final semantic = context.vaultColors;
    final scheme = Theme.of(context).colorScheme;

    final titles = [
      l10n.appTitle,
      l10n.navLibrary,
      l10n.categoriesTitle,
      l10n.settingsTitle,
    ];

    final pages = [
      const DashboardScreen(),
      LibraryScreen(
        selectedCategoryId: _libraryCategoryFilter,
        onClearCategory: () => setState(() => _libraryCategoryFilter = null),
      ),
      CategoriesScreen(
        onSelectCategory: (catId) {
          setState(() {
            _libraryCategoryFilter = catId;
            _selectedIndex = 1;
          });
        },
      ),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (_selectedIndex == 0) ...[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: semantic.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.shield_rounded,
                    size: 19, color: scheme.primary),
              ),
              const SizedBox(width: 10),
            ],
            Text(titles[_selectedIndex]),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(vaultControllerProvider.notifier).lockVault(),
            tooltip: l10n.settingsLockNow,
            icon: const Icon(Icons.lock_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: pages[_selectedIndex],
        ),
      ),
      floatingActionButton: _selectedIndex == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: _openImportSheet,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.importDocumentAction),
            ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: semantic.cardBorder)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.space_dashboard_outlined),
              selectedIcon: const Icon(Icons.space_dashboard_rounded),
              label: l10n.navDashboard,
            ),
            NavigationDestination(
              icon: const Icon(Icons.folder_copy_outlined),
              selectedIcon: const Icon(Icons.folder_copy_rounded),
              label: l10n.navLibrary,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: l10n.navCategories,
            ),
            NavigationDestination(
              icon: const Icon(Icons.tune_outlined),
              selectedIcon: const Icon(Icons.tune_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
