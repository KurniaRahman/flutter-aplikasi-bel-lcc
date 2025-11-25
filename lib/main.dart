import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'splash_screen.dart';
// import 'home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Kita ambil tema gelap dasarnya dulu
    final ThemeData theme = ThemeData.dark();

    return MaterialApp(
      // Judul baru darimu sudah dipakai
      title: 'Smart Bel FPN',
      theme: theme.copyWith(
        // Kita ganti tema gelapnya dengan spesifikasi kita
        scaffoldBackgroundColor: const Color(
          0xFF191970,
        ), // Latar belakang utama
        // Tema warna "biru"
        colorScheme: theme.colorScheme.copyWith(
          primary: Colors.blue[300], // Warna biru untuk elemen utama
          brightness: Brightness.dark,
        ),

        // Terapkan Poppins ke seluruh tema teks aplikasi
        textTheme: GoogleFonts.poppinsTextTheme(theme.textTheme).apply(
          // Atur warna teks default menjadi putih agar kontras
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      debugShowCheckedModeBanner: false,

      // 2. Home diubah ke SplashScreen
      home: const SplashScreen(),
    );
  }
}
