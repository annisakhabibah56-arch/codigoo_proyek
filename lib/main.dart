import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_state.dart';
import 'auth_screens.dart';
import 'config.dart';
import 'i18n.dart';
import 'shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseKey);
  await initLang();
  await app.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([app, langNotifier]),
      builder: (context, _) {
        return MaterialApp(
          title: 'Codigoo - Learn to Code, Shape Your Future',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(false),
          darkTheme: buildTheme(true),
          themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
          home: KeyedSubtree(
            key: ValueKey(langNotifier.value),
            child: app.profile == null ? const AuthScreen() : const ShellScreen(),
          ),
        );
      },
    );
  }
}
