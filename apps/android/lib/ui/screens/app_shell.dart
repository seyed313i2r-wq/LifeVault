// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';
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
      sheetAnimationStyle: vaultOverlayAnimationStyle,
      builder: (_) =>
          ImportDocumentSheet(initialCategoryId: _libraryCategoryFilter),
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
      extendBody: true,
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Row(
            key: ValueKey(_selectedIndex),
            children: [
              if (_selectedIndex == 0) ...[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: semantic.accentSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.shield_rounded,
                    size: 19,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  titles[_selectedIndex],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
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
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final slide = Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: pages[_selectedIndex],
        ),
      ),
      floatingActionButton: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: _selectedIndex == 3
            ? const SizedBox.shrink(key: ValueKey('no-fab'))
            : ScaleTap(
                key: const ValueKey('import-fab'),
                onTap: _openImportSheet,
                child: FloatingActionButton.extended(
                  onPressed: _openImportSheet,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.importDocumentAction),
                ),
              ),
      ),
      bottomNavigationBar: _ModernBottomNavBar(
        selectedIndex: _selectedIndex,
        onSelect: (idx) => setState(() => _selectedIndex = idx),
        items: [
          _NavItemData(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: l10n.navDashboard,
          ),
          _NavItemData(
            icon: Icons.folder_outlined,
            activeIcon: Icons.folder_rounded,
            label: l10n.navLibrary,
          ),
          _NavItemData(
            icon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view_rounded,
            label: l10n.navCategories,
          ),
          _NavItemData(
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings_rounded,
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _ModernBottomNavBar extends StatelessWidget {
  const _ModernBottomNavBar({
    required this.selectedIndex,
    required this.onSelect,
    required this.items,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<_NavItemData> items;

  @override
  Widget build(BuildContext context) {
    final semantic = context.vaultColors;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: semantic.cardBorder, width: 1),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = i == selectedIndex;
              return Expanded(
                child: ScaleTap(
                  onTap: () => onSelect(i),
                  pressedScale: 0.94,
                  child: InkWell(
                    onTap: () => onSelect(i),
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? semantic.accentSoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: selected ? 1.08 : 1.0,
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            child: Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: selected
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.label,
                              maxLines: 1,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: selected
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
