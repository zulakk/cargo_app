import 'package:go_router/go_router.dart';

import 'redirect.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screens.dart';
import 'state/auth_state.dart';

GoRouter createRouter(AuthState auth) => GoRouter(
      initialLocation: '/loading',
      refreshListenable: auth,
      redirect: (context, state) => redirectFor(
        loading: auth.loading,
        role: auth.role,
        path: state.uri.path,
      ),
      routes: [
        GoRoute(path: '/loading', builder: (_, _) => const LoadingScreen()),
        GoRoute(path: '/login', builder: (_, _) => const AuthScreen()),
        GoRoute(
            path: '/register',
            builder: (_, _) => const AuthScreen(register: true)),
        GoRoute(path: '/user', builder: (_, _) => const HomeScreen('Миний ачаа')),
        GoRoute(
            path: '/admin', builder: (_, _) => const HomeScreen('Бүх ачаа')),
      ],
    );
