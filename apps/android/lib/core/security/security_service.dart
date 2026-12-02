// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class SecurityService {
  SecurityService({
    LocalAuthentication? localAuth,
    FlutterSecureStorage? secureStorage,
  })  : _localAuth = localAuth ?? LocalAuthentication(),
        _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const MethodChannel _securityChannel =
      MethodChannel('dev.lifevault.lifevault/security');

  final LocalAuthentication _localAuth;
  final FlutterSecureStorage _secureStorage;

  Future<void> setFlagSecure(bool enabled) async {
    try {
      await _securityChannel.invokeMethod('setFlagSecure', {'enabled': enabled});
    } on MissingPluginException {
      // Ignored in widget tests or non-Android environments.
    } on PlatformException {
      // Ignore if platform window unavailable.
    }
  }

  Future<bool> isBiometricAvailable() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticateBiometric({required String localizedReason}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  String _biometricKey(String vaultId) => 'lv_bio_vmk_$vaultId';

  Future<void> storeBiometricVmk({
    required String vaultId,
    required Uint8List vmk,
  }) async {
    try {
      await _secureStorage.write(
        key: _biometricKey(vaultId),
        value: base64Encode(vmk),
      );
    } on MissingPluginException {
      // Ignore in test harness.
    }
  }

  Future<Uint8List?> readBiometricVmk({required String vaultId}) async {
    try {
      final raw = await _secureStorage.read(key: _biometricKey(vaultId));
      if (raw == null) return null;
      return Uint8List.fromList(base64Decode(raw));
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> clearBiometricVmk({required String vaultId}) async {
    try {
      await _secureStorage.delete(key: _biometricKey(vaultId));
    } on MissingPluginException {
      // Ignore in test harness.
    }
  }
}
