import 'dart:async'; // <-- TAMBAHAN
import 'package:flutter/material.dart';
import 'ble_service.dart';
import 'peserta_card.dart';

class JuryModeScreen extends StatefulWidget {
  const JuryModeScreen({super.key});

  @override
  State<JuryModeScreen> createState() => _JuryModeScreenState();
}

class _JuryModeScreenState extends State<JuryModeScreen> {
  // Variabel state utama (sama seperti mode klasik)
  int? winnerIndex;
  bool get isLocked => winnerIndex != null;

  // --- TAMBAHAN: Koneksi ke BLE Service ---
  final BleService _bleService = BleService.instance;
  StreamSubscription? _dataSubscription; // Penampung listener

  // --- LOGIKA SIMULASI DIHAPUS ---
  // void _simulatePress(int index) { ... }

  // --- MODIFIKASI: Aksi ini sekarang MENGIRIM PERINTAH ---
  void _resetGame() {
    // Hapus setState dari sini
    // setState(() {
    //   winnerIndex = null;
    // });

    // Kirim perintah RESET ke ESP32
    _bleService.write("RESET");
    print("Perintah: RESET dikirim.");
  }

  @override
  void initState() {
    super.initState();
    // --- TAMBAHAN: Mulai Mendengarkan Data dari BLE ---
    _dataSubscription = _bleService.dataStream.listen((data) {
      if (!mounted) return;
      print("Data diterima (Juri): $data");

      if (data.startsWith("W")) {
        // "W1", "W2", dst.
        int index = int.parse(data.substring(1)) - 1;
        if (index >= 0 && index < 6) {
          setState(() {
            winnerIndex = index;
          });
        }
      } else if (data == "RESET_ACK") {
        // ESP32 konfirmasi reset, baru update UI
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
      appBar: AppBar(
        title: const Text("Mode Juri / Host"),
        backgroundColor: const Color(0xFF611c24),
        elevation: 0,
      ),
      body: Container(
        // Background gradasi yang sama
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFdbd1c8), Color(0xFFdbd1c8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // 1. KARTU STATUS UTAMA
            _buildStatusDisplayCard(),

            // 2. TOMBOL RESET JURI (FITUR UTAMA)
            // (onTap-nya sudah benar memanggil _resetGame yang baru)
            _buildResetButton(),

            // 3. GRID 6 KARTU PESERTA (3 KOLOM)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 kolom
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1 / 1.2, // Kartu sedikit potret
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return ParticipantCard(
                    name: "PESERTA ${index + 1}",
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
              : [Colors.black.withOpacity(0.2), Colors.black.withOpacity(0.4)],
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
          ),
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
            isLocked
                ? "PESERTA ${winnerIndex! + 1} MENEKAN!"
                : "SISTEM STANDBY",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            isLocked ? "Menunggu tombol dilepas..." : "Silakan tekan tombol...",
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

  /// Widget untuk Tombol Reset Juri
  Widget _buildResetButton() {
    // Tombol akan muncul/hilang dengan animasi opacity
    return AnimatedOpacity(
      opacity: isLocked ? 1.0 : 0.0, // Muncul saat terkunci
      duration: const Duration(milliseconds: 300),
      child: isLocked
          ? Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              // Dekorasi 3D Card yang sama, tapi warna merah
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade700, Colors.redAccent.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap:
                      _resetGame, // Panggil fungsi reset (yang sudah di-update)
                  borderRadius: BorderRadius.circular(16),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.stop_circle_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Text(
                          "RESET MANUAL",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox(height: 76), // Kasih jarak agar layout tidak loncat
    );
  }
}
