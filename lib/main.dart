import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAmfkwhQIm8sh1Xf1g664Ts11CKxq9KyGc",
      authDomain: "sasak-mobile-v2.firebaseapp.com",
      projectId: "sasak-mobile-v2",
      storageBucket: "sasak-mobile-v2.firebasestorage.app",
      messagingSenderId: "531938329565",
      appId: "1:531938329565:web:2a44a66202b956ab332c34",
    ),
  );
} else {
  await Firebase.initializeApp();
}
  runApp(const MobileApp());
}

class MobileApp extends StatelessWidget {
  const MobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Личный кабинет',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  Future<void> signIn(BuildContext context) async {
    try {
      final provider = GithubAuthProvider();
      if (kIsWeb) {
  await FirebaseAuth.instance.signInWithPopup(provider);
} else {
  await FirebaseAuth.instance.signInWithProvider(provider);
}
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка входа: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Личный кабинет'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              final account = snapshot.data;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 100,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    account == null
                        ? 'Добро пожаловать!'
                        : 'Привет, ${account.displayName ?? account.email ?? account.uid}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 16),
                  if (account == null)
                    FilledButton(
                      onPressed: () => signIn(context),
                      child: const Text('Войти через GitHub'),
                    )
                  else
                    FilledButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      child: const Text('Выйти из аккаунта'),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
