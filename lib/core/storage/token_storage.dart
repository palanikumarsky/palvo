import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the access and refresh tokens in the Keychain (iOS) or
/// Keystore-backed storage (Android). Never in SharedPreferences.
class TokenStorage {
  static const String _tokensKey = 'auth_tokens';
  static const String _hasLaunchedKey = 'has_launched_before';

  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // Readable after the first unlock (so background work can use
            // it), and never synced or restored to another device.
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  /// iOS keeps Keychain items after the app is uninstalled, so a reinstall
  /// would sign in as whoever used it before. SharedPreferences *is* wiped on
  /// uninstall, so a missing flag means this is a fresh install.
  ///
  /// Call once at startup, before [read].
  Future<void> clearIfFreshInstall() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_hasLaunchedKey) ?? false) return;
    await clear();
    await prefs.setBool(_hasLaunchedKey, true);
  }

  Future<void> save(AuthTokens tokens) {
    // One entry so the two tokens can't get out of step.
    return _storage.write(key: _tokensKey, value: jsonEncode(tokens.toJson()));
  }

  /// The stored tokens, or null when signed out or the entry is unreadable.
  Future<AuthTokens?> read() async {
    try {
      final raw = await _storage.read(key: _tokensKey);
      if (raw == null) return null;
      return AuthTokens.fromStorage(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Corrupt entry or a Keystore key lost after a backup restore: treat
      // as signed out rather than crash on launch.
      await clear();
      return null;
    }
  }

  Future<void> clear() => _storage.delete(key: _tokensKey);
}
