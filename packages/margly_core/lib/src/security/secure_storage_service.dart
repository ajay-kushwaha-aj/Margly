import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Encrypted local storage abstraction backed by Android Keystore / iOS Keychain
/// via platform channel `in.margly.app/secure_storage`.
///
/// Auth tokens, session IDs, and sensitive KYC metadata must NEVER be persisted
/// in plain `SharedPreferences`. Falls back to volatile in-memory storage on
/// web/unit tests so tokens are never written unencrypted to disk.
class MarglySecureStorage {
  static const MethodChannel _channel =
      MethodChannel('in.margly.app/secure_storage');

  final Map<String, String> _memoryFallback = {};
  final bool _useNativeChannel;

  MarglySecureStorage({bool? useNativeChannel})
      : _useNativeChannel = useNativeChannel ??
            (!kIsWeb &&
                (defaultTargetPlatform == TargetPlatform.android ||
                    defaultTargetPlatform == TargetPlatform.iOS));

  static final MarglySecureStorage instance = MarglySecureStorage();

  Future<void> write({required String key, required String value}) async {
    if (_useNativeChannel) {
      try {
        await _channel.invokeMethod<void>('write', {
          'key': key,
          'value': value,
        });
        return;
      } on MissingPluginException {
        // Safe volatile fallback when running without native host handler
      } on PlatformException {
        // Do not silently write secrets to plain SharedPreferences
      }
    }
    _memoryFallback[key] = value;
  }

  Future<String?> read({required String key}) async {
    if (_useNativeChannel) {
      try {
        return await _channel.invokeMethod<String>('read', {'key': key});
      } on MissingPluginException {
        // Fallback below
      } on PlatformException {
        return null;
      }
    }
    return _memoryFallback[key];
  }

  Future<void> delete({required String key}) async {
    _memoryFallback.remove(key);
    if (_useNativeChannel) {
      try {
        await _channel.invokeMethod<void>('delete', {'key': key});
      } on MissingPluginException {
        // Ignore
      } on PlatformException {
        // Ignore
      }
    }
  }

  Future<void> deleteAll() async {
    _memoryFallback.clear();
    if (_useNativeChannel) {
      try {
        await _channel.invokeMethod<void>('deleteAll');
      } on MissingPluginException {
        // Ignore
      } on PlatformException {
        // Ignore
      }
    }
  }
}
