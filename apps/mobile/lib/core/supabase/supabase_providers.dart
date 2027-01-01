import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import '../../core/supabase/supabase_config.dart';

// Removed authServiceProvider as it's redundant with static SupabaseService

final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseConfig.client.auth.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).value?.session?.user;
});

final connectivityProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
});

/// Fetches the user's profile information (username, avatar, etc.)
final userProfileProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);

  // Return a stream of the profile for the current user
  return SupabaseConfig.client
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', user.id)
      .map((list) => list.isNotEmpty ? list.first : null);
});

// NOTE: two former remote-stream providers were removed in the 2027-01-01
// audit: `remoteStatsProvider` streamed from a `user_stats` table that has
// never existed, and `remoteTodayRecordProvider` used primaryKey ['id'] on
// `daily_records`, whose PK is actually (user_id, date). Neither had any
// consumers; daily-record sync goes through SyncManager instead.
