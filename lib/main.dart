import 'package:final_test_184/screens/admin/admin_dashboard_screen.dart';
import 'package:final_test_184/screens/auth/login_screen.dart';
import 'package:final_test_184/screens/user/quiz_list_screen.dart';
import 'package:final_test_184/services/auth_service.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CET QUIZ 184',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return StreamBuilder<User?>(
      stream: authService.user,
      builder: (_, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final User? user = snapshot.data;
        if (user != null) {
          return RoleBasedRedirect(uid: user.uid);
        } else {
          return LoginScreen();
        }
      },
    );
  }
}

class RoleBasedRedirect extends StatelessWidget {
  final String uid;
  const RoleBasedRedirect({Key? key, required this.uid}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return FutureBuilder<String>(
      future: firestoreService.getUserRole(uid),
      builder: (_, AsyncSnapshot<String> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          final String role = snapshot.data!;
          if (role == 'admin') {
            return AdminDashboardScreen();
          } else {
            return QuizListScreen();
          }
        } else {
          return QuizListScreen();
        }
      },
    );
  }
}
