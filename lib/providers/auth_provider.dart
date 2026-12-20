import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preferences_provider.dart';

const _usernameKey = 'username';

/// State = the logged-in username, or `null` when logged out.
class AuthNotifier extends Notifier<String?> {
  @override
  String? build() {
    return ref.read(sharedPreferencesProvider).getString(_usernameKey);
  }

  Future<void> login(String username) async {
    await ref.read(sharedPreferencesProvider).setString(_usernameKey, username);
    state = username;
  }

  Future<void> logout() async {
    await ref.read(sharedPreferencesProvider).remove(_usernameKey);
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);
