import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'domain/rules.dart';
import 'redirect.dart';
import 'screens/auth_screen.dart';
import 'screens/cargo_detail.dart';
import 'screens/home_screens.dart';
import 'state/auth_state.dart';
import 'state/cargo_state.dart';

GoRoute _home(String path) => GoRoute(
      path: path,
      builder: (_, _) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'cargo/:track',
          builder: (_, state) => CargoDetail(state.pathParameters['track']!),
        ),
      ],
    );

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
        ShellRoute(
          builder: (_, _, child) => ChangeNotifierProvider(
            create: (_) => CargoState(isAdmin: auth.role == Role.admin),
            child: child,
          ),
          routes: [_home('/user'), _home('/admin')],
        ),
      ],
    );
