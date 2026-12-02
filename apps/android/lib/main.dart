// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'state/vault_controller.dart';
import 'ui/screens/app_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/unlock_screen.dart';
import 'ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: LifeVaultApp()));
}

class LifeVaultApp extends ConsumerStatefulWidget {
  const LifeVaultApp({super.key});

  @override
  ConsumerState<LifeVaultApp> createState() => _LifeVaultAppState();
}

class _LifeVaultAppState extends ConsumerState<LifeVaultApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-lock vault when app goes to background for privacy safety.
    if (state == AppLifecycleState.paused) {
      final current = ref.read(vaultControllerProvider);
      if (current.gate == VaultGateState.unlocked) {
        ref.read(vaultControllerProvider.notifier).lockVault();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultControllerProvider);
    final locale = vaultState.isPersian
        ? const Locale('fa', 'IR')
        : const Locale('en', 'US');

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LifeVault',
      locale: locale,
      supportedLocales: const [
        Locale('fa', 'IR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: vaultState.themePreference.toThemeMode(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final scale = Tween<double>(begin: 0.985, end: 1.0).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
        child: switch (vaultState.gate) {
          VaultGateState.loading => const _SplashGate(key: ValueKey('loading')),
          VaultGateState.onboarding =>
            const OnboardingScreen(key: ValueKey('onboarding')),
          VaultGateState.locked => const UnlockScreen(key: ValueKey('locked')),
          VaultGateState.unlocked => const AppShell(key: ValueKey('unlocked')),
        },
      ),
    );
  }
}

class _SplashGate extends StatelessWidget {
  const _SplashGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
