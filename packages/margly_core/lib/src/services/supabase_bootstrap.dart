import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';
import '../models/models.dart';

/// Singleton bootstrap & Phone OTP Auth helper for Margly Driver & Partner apps.
/// Supports Supabase Dashboard **Test Phone Numbers** directly with zero extra
/// SMS gateway config.
abstract final class MarglySupabase {
  static bool _initialized = false;
  static MarglyEnvConfig _config = const MarglyEnvConfig();

  static MarglyEnvConfig get config => _config;
  static bool get isLive => _initialized && !_config.useMockData;

  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => _initialized ? client.auth.currentUser : null;

  /// Initializes Supabase if `SUPABASE_URL` & `SUPABASE_PUBLISHABLE_KEY` (or
  /// `SUPABASE_ANON_KEY`) were passed via `--dart-define` and `USE_MOCK_DATA=false`.
  static Future<bool> initializeFromEnv({MarglyEnvConfig? overrideConfig}) async {
    _config = overrideConfig ?? MarglyEnvConfig.fromDartDefine();
    if (_config.useMockData || !_config.hasLiveSupabase) {
      return false;
    }
    if (_initialized) return true;
    try {
      await Supabase.initialize(
        url: _config.supabaseUrl,
        publishableKey: _config.supabaseAnonKey,
      );
      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('[MarglySupabase] Init skipped: $e');
      return false;
    }
  }

  /// Sends a 6-digit SMS OTP via Supabase Auth (works with Dashboard Test Numbers).
  /// Returns `null` on success or a user-friendly error message.
  static Future<String?> sendPhoneOtp(String normalizedPhone) async {
    try {
      await client.auth.signInWithOtp(phone: normalizedPhone);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Unable to send OTP: $e';
    }
  }

  /// Verifies the SMS OTP and returns `null` on success or an error message.
  static Future<String?> verifyPhoneOtp({
    required String normalizedPhone,
    required String token,
  }) async {
    try {
      final res = await client.auth.verifyOTP(
        phone: normalizedPhone,
        token: token.trim(),
        type: OtpType.sms,
      );
      if (res.user == null) {
        return 'OTP verification failed. Please try again.';
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'OTP verification failed: $e';
    }
  }

  /// Signs out of the live Supabase Auth session (safe no-op if offline).
  static Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await client.auth.signOut();
    } catch (_) {}
  }

  /// Ensures the authenticated user has a profile row in `public.users`
  /// (and `public.mechanics` for Partner accounts) **without overwriting**
  /// an existing user's saved name or KYC status.
  static Future<({String name, bool isKycVerified})> ensureUserProfile({
    required UserRole role,
    required String name,
    required String phone,
    String? shopName,
    String? corridor,
  }) async {
    final fallbackName = name.trim().isEmpty ? 'Margly User' : name.trim();
    final user = currentUser;
    if (user == null) {
      return (name: fallbackName, isKycVerified: false);
    }

    final existing = await client
        .from('users')
        .select('name, kyc_status')
        .eq('id', user.id)
        .maybeSingle();

    final roleStr = switch (role) {
      UserRole.mechanic => 'mechanic',
      UserRole.fleetOwner => 'fleet_owner',
      UserRole.admin => 'admin',
      UserRole.driver => 'driver',
    };

    String resolvedName = fallbackName;
    bool isVerified = false;

    if (existing != null) {
      final dbName = (existing['name'] ?? '').toString().trim();
      if (dbName.isNotEmpty) resolvedName = dbName;
      isVerified = existing['kyc_status'] == 'verified';
    } else {
      await client.from('users').insert({
        'id': user.id,
        'role': roleStr,
        'name': fallbackName,
        'phone': phone,
        'language': 'hi',
      });
    }

    if (role == UserRole.mechanic) {
      final mechExisting = await client
          .from('mechanics')
          .select('user_id')
          .eq('user_id', user.id)
          .maybeSingle();
      if (mechExisting == null) {
        await client.from('mechanics').insert({
          'user_id': user.id,
          'shop_name': (shopName != null && shopName.trim().isNotEmpty)
              ? shopName.trim()
              : '$resolvedName Highway Care',
          'location': 'SRID=4326;POINT(76.3820 27.9889)',
          'highway_corridor': corridor ?? 'NH-48 Neemrana',
          'is_online': true,
          'availability_status': 'available',
        });
      }
    }

    return (name: resolvedName, isKycVerified: isVerified);
  }

  /// Updates the signed-in user's display name in `public.users`.
  static Future<void> updateUserName(String newName) async {
    final user = currentUser;
    if (!isLive || user == null) return;
    final cleaned = newName.trim();
    if (cleaned.isEmpty) return;
    try {
      await client.from('users').update({'name': cleaned}).eq('id', user.id);
    } catch (e) {
      debugPrint('[MarglySupabase] updateUserName failed: $e');
    }
  }
}

