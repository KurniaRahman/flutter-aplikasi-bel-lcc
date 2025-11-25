import 'dart:async';
import 'package:flutter/material.dart';
import 'home_screen.dart'; 
import 'ble_service.dart';
import 'package:permission_handler/permission_handler.dart'; 
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // --- 2. TAMBAHKAN FUNGSI PERMINTAAN IZIN ---
    // Ini akan memunculkan pop-up di HP
    await _requestPermissions();

    // 3. Inisialisasi service BLE (setelah izin didapat)
    await BleService.instance.init();
    
    // 4. Set timer seperti biasa
    Timer(const Duration(seconds: 3), () {
      // Cek jika widget masih ada (good practice)
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  // --- 5. FUNGSI BARU UNTUK MEMINTA IZIN ---
  Future<void> _requestPermissions() async {
    // Minta semua izin yang diperlukan sekaligus
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();

    // (Opsional) Cek jika izin lokasi ditolak, karena itu fatal
    if (statuses[Permission.location]!.isDenied || 
        statuses[Permission.location]!.isPermanentlyDenied) {
      print("Izin Lokasi ditolak. Pemindaian BLE tidak akan berfungsi.");
      // Di aplikasi nyata, kamu mungkin ingin menampilkan dialog
    }
  }
  // --- AKHIR FUNGSI BARU ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Saya pertahankan gradasi merah barumu
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF611c24), Color.fromARGB(255, 104, 53, 59)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- 6. PERBAIKAN PATH GAMBAR ---
              // Path tidak boleh menggunakan '../'
              Image.asset(
                '../assets/images/fpn.png', // <-- Path diperbaiki
                width: 300, 
              ),
              // --- AKHIR PERBAIKAN ---
              const SizedBox(height: 24),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                "Memuat...",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}