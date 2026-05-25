import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:iot_app/l10n/app_localizations.dart';

import 'pages/login_page.dart';
import 'pages/home_page.dart'; // Đảm bảo class bên trong file này tên là HomePage
import 'pages/admin_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// Chuyển sang StatefulWidget để quản lý việc thay đổi ngôn ngữ (Locale) động
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // Hàm static để các màn hình con (như dashboard_screen) có thể gọi: MyApp.setLocale(context, ...)
  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale = const Locale('vi'); // Ngôn ngữ mặc định ban đầu

  // Hàm cập nhật trạng thái ngôn ngữ toàn ứng dụng
  void changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  Future<Widget> getStartPage() async {
    final prefs = await SharedPreferences.getInstance();

    bool loggedIn = prefs.getBool("loggedIn") ?? false;
    String role = prefs.getString("role") ?? "";

    if (!loggedIn) {
      return const LoginPage();
    }

    if (role == "ADMIN") {
      return const AdminPage();
    }

    // Đổi từ HomeNavigation() thành HomePage() theo cấu trúc file pages/home_page.dart
    return const HomePage(); 
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _locale, // Sử dụng biến trạng thái _locale thay vì fix cứng hằng số const
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('vi'),
        Locale('en'),
      ],
      home: FutureBuilder<Widget>(
        future: getStartPage(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!;
        },
      ),
    );
  }
}