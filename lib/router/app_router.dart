import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/country.dart';
import '../providers/auth_provider.dart';
import '../screens/chat_screen.dart';
import '../screens/details_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';

abstract class AppRoutes {
  static const login = '/login';
  static const home = '/';
  static const favorites = '/favorites';
  static const chat = '/chat';
  static const details = '/country/:code';

  static String detailsOf(String code) => '/country/$code';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Tells GoRouter to re-run `redirect` whenever the auth state changes.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authProvider, (_, _) => refresh.value++);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider) != null;
      final isGoingToLogin = state.matchedLocation == AppRoutes.login;

      if (!isLoggedIn && !isGoingToLogin) return AppRoutes.login;
      if (isLoggedIn && isGoingToLogin) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) =>
            ChatScreen(initialPrompt: state.extra as String?),
      ),
      GoRoute(
        path: AppRoutes.details,
        builder: (context, state) => DetailsScreen(
          countryCode: state.pathParameters['code']!,
          country: state.extra as Country?,
        ),
      ),
    ],
  );
});
