// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifevault/core/crypto/vault_crypto.dart';
import 'package:lifevault/core/security/security_service.dart';
import 'package:lifevault/core/storage/vault_storage.dart';
import 'package:lifevault/main.dart';
import 'package:lifevault/state/vault_controller.dart';

void main() {
  testWidgets(
      'Full Milestone 1 flow: Onboarding -> Create Vault -> Dashboard -> Library -> Categories -> Settings',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tempDir = await tester.runAsync(
      () => Directory.systemTemp.createTemp('lifevault_widget_'),
    );
    addTearDown(() async {
      await tester.runAsync(() async {
        if (tempDir != null && await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
    });

    final storage = VaultStorage(rootDirectoryOverride: tempDir);
    final security = SecurityService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultControllerProvider.overrideWith((ref) {
            return VaultController(
              storage: storage,
              security: security,
              kdfParamsOverride: const Argon2idParams(
                memoryKiB: 1024,
                iterations: 1,
                parallelism: 1,
              ),
            )..bootstrap();
          }),
        ],
        child: const LifeVaultApp(),
      ),
    );

    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('LifeVault').evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Default startup language is Persian (fa-IR) RTL.
    expect(find.text('LifeVault'), findsOneWidget);
    expect(find.text('ساخت گاوصندوق محلی'), findsOneWidget);

    // 2. Switch live to English via quick toggle pill ('EN').
    await tester.tap(find.text('EN'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Create Local Vault'), findsOneWidget);

    // 3. Create encrypted vault.
    final startBtn = find.text('Create Local Vault');
    await tester.ensureVisible(startBtn);
    await tester.pump();
    await tester.tap(startBtn);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Create Your Vault'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'test-vault-passphrase');
    await tester.enterText(fields.at(1), 'test-vault-passphrase');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    final initBtn = find.text('Initialize Encrypted Vault');
    await tester.ensureVisible(initBtn);
    await tester.pump();
    await tester.tap(initBtn);
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Personal Vault').evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 300));

    // 4. Dashboard loaded with sample records button.
    expect(find.text('Personal Vault'), findsOneWidget);
    final demoBtn = find.text('Add Sample Bilingual Records');
    await tester.ensureVisible(demoBtn);
    await tester.pump();
    await tester.tap(demoBtn);
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('بیمه‌نامه شخص ثالث خودرو').evaluate().isNotEmpty) break;
    }
    expect(find.text('کارت ملی هوشمند'), findsWidgets);

    // 5. Navigate to Library, Categories, and Settings.
    await tester.tap(find.text('Library'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Passport — گذرنامه'), findsOneWidget);

    await tester.tap(find.text('Categories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Identity & Civil'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Security & Privacy'), findsOneWidget);

    // Switch back to Persian inside Settings.
    await tester.tap(find.text('فارسی (Persian)'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('امنیت و حریم خصوصی'), findsOneWidget);
  });
}
