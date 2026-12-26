import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'router.dart';
import 'state/auth_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = AuthState();
  final router = createRouter(auth);
  runApp(
    ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp.router(title: 'Карго', routerConfig: router),
    ),
  );
}
