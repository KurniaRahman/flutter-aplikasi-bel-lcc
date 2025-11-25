import 'dart:async'; // <-- TAMBAHAN
import 'package:flutter/material.dart';
import 'ble_service.dart'; 
import 'peserta_card.dart';

class ClassicModeScreen extends StatefulWidget {
  const ClassicModeScreen({super.key});

  @override
  State<ClassicModeScreen> createState() => _ClassicModeScreenState();
}

class _ClassicModeScreenState extends State<ClassicModeScreen> {
  // Variabel state utama:
  int? winnerIndex;
  bool get isLocked => winnerIndex != null;

  // --- TAMBAHAN: Koneksi ke BLE Service ---
  final BleService _bleService = BleService.instance;
  StreamSubscription? _dataSubscription; // Penampung listener

  // --- LOGIKA SIMULASI DIHAPUS ---

  @override
  void initState() {
    super.initState();
    // --- TAMBAHAN: Mulai Mendengarkan Data dari BLE ---
    _dataSubscription = _bleService.dataStream.listen((data) {
      // PENTING: Cek jika widget masih ada di tree
      if (!mounted) return;

      print("Data diterima (Klasik): $data");

      if (data.startsWith("W")) {
        // "W1", "W2", dst.
        int index = int.parse(data.substring(1)) - 1;
        if (index >= 0 && index < 6) {
          setState(() {
            winnerIndex = index;
          });
        }
      } else if (data == "RESET_ACK") {
        // Tombol fisik dilepas, ESP32 kirim konfirmasi reset
        setState(() {
          winnerIndex = null;
        });
      }
    });
  }

  @override
  void dispose() {
    // --- TAMBAHAN: Berhenti Mendengarkan ---
    _dataSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. AppBar dengan tombol kembali otomatis
      appBar: AppBar(
        title: const Text("Mode Klasik"),
        backgroundColor: const Color(0xFF611c24), // Sesuaikan dengan warna BG
        elevation: 0,
      ),
      body: Container(
        // Background gradasi yang sama dengan home
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFdbd1c8), Color(0xFFdbd1c8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // 2. KARTU STATUS UTAMA (Permintaanmu)
            _buildStatusDisplayCard(),

            // 3. GRID 6 KARTU PESERTA
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 kolom (sudah benar)
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1 / 1.1, // Kartu sedikit potret
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return ParticipantCard(
                    name: "PESERTA ${index + 1}",
                    // Kartu akan 'aktif' jika indeksnya cocok dengan pemenang
                    isActive: winnerIndex == index,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // --- Tombol Simulasi DIHAPUS ---
    );
  }

  /// Widget untuk Kartu Status Utama di bagian atas
  Widget _buildStatusDisplayCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        // Gradasi kartu yang menonjol
        gradient: LinearGradient(
          colors: isLocked
              ? [Colors.cyan.shade700, Colors.cyan.shade400]
              : [
                  Colors.black.withOpacity(0.2),
                  Colors.black.withOpacity(0.4)
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLocked ? Colors.cyan : Colors.white24,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isLocked
                ? Colors.cyan.withOpacity(0.5)
                : Colors.black.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 3,
          )
        ],
      ),
      child: Column(
        children: [
          Icon(
            isLocked ? Icons.emoji_events : Icons.hourglass_empty,
            size: 40,
            color: isLocked ? Colors.amber : Colors.white,
          ),
          const SizedBox(height: 10),
          Text(
            isLocked ? "PESERTA ${winnerIndex! + 1} MENEKAN!" : "SISTEM STANDBY",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            isLocked
                ? "Menunggu tombol dilepas..."
                : "Silakan tekan tombol...",
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}