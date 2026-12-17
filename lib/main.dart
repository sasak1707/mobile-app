import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

const webVapidKey = String.fromEnvironment('FCM_WEB_VAPID_KEY');
final messengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyCzIDNNRUPXefkYl9nQpZ-yroyEQiHoTKA',
        authDomain: 'mobile-app-2da33.firebaseapp.com',
        projectId: 'mobile-app-2da33',
        storageBucket: 'mobile-app-2da33.firebasestorage.app',
        messagingSenderId: '46233112628',
        appId: '1:46233112628:web:063eab79cfe3c02d44ba61',
        measurementId: 'G-6JEZMHYMR9',
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Mobile App',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  StreamSubscription<RemoteMessage>? subscription;
  String? token;
  String status = '';
  bool busy = false;

  @override
  void initState() {
    super.initState();
    subscription = FirebaseMessaging.onMessage.listen((message) {
      final messenger = messengerKey.currentState;
      if (!mounted || messenger == null) return;
      final title = message.notification?.title ?? 'Уведомление';
      final body = message.notification?.body ?? '';
      messenger.hideCurrentMaterialBanner();
      messenger.showMaterialBanner(
        MaterialBanner(
          backgroundColor: const Color(0xFF176B58),
          leading: const Icon(Icons.notifications_active, color: Colors.white),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              Text(body, style: const TextStyle(color: Colors.white)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: messenger.hideCurrentMaterialBanner,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      );
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  Future<void> enablePush() async {
    if (busy) return;
    setState(() {
      busy = true;
      status = 'Подключение...';
    });
    try {
      if (kIsWeb && webVapidKey.isEmpty) {
        throw Exception('Не задан FCM_WEB_VAPID_KEY');
      }
      final messaging = FirebaseMessaging.instance;
      if (kIsWeb && !await messaging.isSupported()) {
        throw Exception('Браузер не поддерживает FCM');
      }
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        if (mounted) setState(() => status = 'Уведомления запрещены');
        return;
      }
      final result = kIsWeb
          ? await messaging.getToken(
              vapidKey: webVapidKey,
              serviceWorkerScriptPath:
                  Uri.base.resolve('firebase-messaging-sw.js').toString(),
            )
          : await messaging.getToken();
      if (!mounted) return;
      setState(() {
        token = result;
        status = result == null ? 'Токен недоступен' : 'Уведомления подключены';
      });
    } catch (e) {
      if (mounted) setState(() => status = 'Ошибка: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> copyToken() async {
    if (token == null) return;
    await Clipboard.setData(ClipboardData(text: token!));
    if (mounted) {
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('FCM-токен скопирован')),
      );
    }
  }

  Future<void> login(BuildContext context) async {
    try {
      final provider = GithubAuthProvider();

      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(provider);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Авторизация'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              final user = snapshot.data;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_circle, size: 90),
                  const SizedBox(height: 20),
                  Text(
                    user == null
                        ? 'Вход в приложение'
                        : 'Вы вошли как: ${user.displayName ?? user.email ?? user.uid}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22),
                  ),
                  
                  const SizedBox(height: 24),
                  if (user == null)
                    FilledButton(
                      onPressed: () => login(context),
                      child: const Text('Войти через GitHub'),
                    )
                  else
                    FilledButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      child: const Text('Выйти из аккаунта'),
                    ),
                  if (user != null)
  Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FilledButton.icon(
      icon: const Icon(Icons.person),
      label: const Text('Личный кабинет'),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ProfilePage(),
          ),
        );
      },
    ),
  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: busy ? null : enablePush,
                    icon: const Icon(Icons.notifications),
                    label: const Text('Включить уведомления'),
                  ),
                  if (status.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(status, textAlign: TextAlign.center),
                    ),
                  if (token != null)
                    TextButton.icon(
                      onPressed: copyToken,
                      icon: const Icon(Icons.copy),
                      label: const Text('Скопировать FCM-токен'),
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

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<User?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = loadUser();
  }

  Future<User?> loadUser() async {
    await FirebaseAuth.instance.currentUser?.reload();
    return FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Личный кабинет'),
        centerTitle: true,
      ),
      body: FutureBuilder<User?>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Ошибка загрузки данных'),
            );
          }

          final user = snapshot.data;

          if (user == null) {
            return const Center(
              child: Text('Пользователь не найден'),
            );
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: user.photoURL != null
                        ? NetworkImage(user.photoURL!)
                        : null,
                    child: user.photoURL == null
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    user.displayName ?? 'Пользователь',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Email: ${user.email ?? "Не указан"}',
                  ),
                  const SizedBox(height: 12),
                  const Text('Авторизация через GitHub'),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Обновить данные'),
                    onPressed: () {
                      setState(() {
                        _userFuture = loadUser();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Назад'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
