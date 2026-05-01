import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_config.dart';
import 'models/auth_state.dart';
import 'services/api_client.dart';
import 'screens/login_screen.dart';
import 'screens/member_home_screen.dart';
import 'screens/admin_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlutterApp());
}

class FlutterApp extends StatelessWidget {
  const FlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<AuthState>(
          create: (_) => AuthState(apiClient)..tryRestoreSession(),
        ),
      ],
      child: MaterialApp(
        title: 'Club Membership',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          useMaterial3: true,
        ),
        home: const RootRouter(),
      ),
    );
  }
}

class RootRouter extends StatelessWidget {
  const RootRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    switch (auth.role) {
      case UserRole.admin:
        return const AdminHomeScreen();
      case UserRole.member:
        return const MemberHomeScreen();
      case UserRole.none:
      default:
        return const LoginScreen();
    }
  }
}