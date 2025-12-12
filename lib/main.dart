import 'package:flutter/material.dart';
import 'screens/home_screens.dart';
import 'screens/login_screens.dart';
import 'services/api_services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Portal Berita',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Gunakan FutureBuilder untuk cek status login di awal
      home: FutureBuilder<bool>(
        future: ApiService().isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          // Jika true (ada token) -> Home, jika false -> Login
          if (snapshot.data == true) {
            return HomeScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}