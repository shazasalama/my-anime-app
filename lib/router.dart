import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'home_page.dart';
import 'fav_page.dart';
import 'login_page.dart';
import 'signup_page.dart';

final router = GoRouter(
  initialLocation: '/login',

  redirect: (context, state) {
    final loggedIn = AuthService.instance.currentUser != null;

    final isAuthPage =
        state.matchedLocation == '/login' || state.matchedLocation == '/signup';

    if (!loggedIn && !isAuthPage) {
      return '/login';
    }

    if (loggedIn && isAuthPage) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/fav',
      builder: (context, state) {
        final onFavoritesChanged = state.extra as VoidCallback?;

        return FavPage(onFavoritesChanged: onFavoritesChanged);
      },
    ),
  ],
);
