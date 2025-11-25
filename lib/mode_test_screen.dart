import 'dart:async';
import 'package:flutter/material.dart';
// TODO: Pastikan 'fpn_bel' adalah nama package projectmu yang benar
import 'package:fpn_bel/ble_service.dart'; 
import 'peserta_card.dart'; 
import 'test_button_card.dart'; 

class TestingModeScreen extends StatefulWidget {
  const TestingModeScreen({super.key});

  @override
  State<TestingModeScreen> createState() => _TestingModeScreenState();
}

class _TestingModeScreenState extends State<TestingModeScreen> {
  // --- State untuk TES INPUT (Bel ke App) ---
  List<bool> physicalButtonStatus = List.filled(6, false);

  // --- Koneksi ke BLE Service ---
  final BleService _bleService = BleService.instance;
  StreamSubscription? _dataSubscription; // Penampung listener

  @override
  void initState() {
    super.initState();
    // --- Mulai Mendengarkan Data dari BLE ---
    _dataSubscription = _bleService.dataStream.listen((data) {
      if (!mounted) return;
      print("Data diterima (Tes): $data");

      // ESP32 mengirim "P1", "P2", dst. saat tombol fisik ditekan
      if (data.startsWith("P")) {
        int index = int.parse(data.substring(1)) - 1;
        if (index >= 0 && index < 6) {
          setState(() {
            physicalButtonStatus[index] = true;
          });
          // Set timer untuk mematikan highlight setelah 1 detik
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (mounted) {
              setState(() {
                physicalButtonStatus[index] = false;
              });
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    // --- Berhenti Mendengarkan ---
    _dataSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tes & Diagnostik"),
        backgroundColor: const Color(0xFF611c24), // Warna barumu
        elevation: 0,
      ),
      body: Container(
        // Background barumu
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFdbd1c8), Color(0xFFdbd1c8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // --- BAGIAN 1: TES OUTPUT (APP KE BEL) ---
            _buildSectionTitle(
                icon: Icons.upload, title: "Tes Output (App ke Bel)"),
            Padding( // <-- Tambahan Padding Deskripsi
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                "Tekan dan tahan tombol di bawah untuk menyalakan LED/Relay.",
                textAlign: TextAlign.center,
                style: TextStyle(color: const Color(0xFF611c24).withOpacity(0.8)),
              ),
            ),
            GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // --- Tombol Tes LED 1-6 (Menggunakan GestureDetector) ---
                ...List.generate(6, (index) {
                  return GestureDetector( // <-- Dibungkus GestureDetector
                    onTapDown: (_) { // <-- Saat ditekan
                      _bleService.write("L${index + 1}"); 
                    },
                    onTapUp: (_) { // <-- Saat dilepas
                      _bleService.write("OFF"); 
                    },
                    onTapCancel: () { // <-- Jika jari geser keluar
                       _bleService.write("OFF");
                    },
                    child: TestButtonCard( // Tampilan tombol tetap sama
                      label: "LED ${index + 1}",
                      icon: Icons.lightbulb_outline,
                      onTap: () {}, // onTap asli dikosongkan
                    ),
                  );
                }),
                
                // --- Tombol Tes Relay (Menggunakan GestureDetector) ---
                GestureDetector( // <-- Dibungkus GestureDetector
                  onTapDown: (_) { // <-- Saat ditekan
                    _bleService.write("R1"); 
                  },
                  onTapUp: (_) { // <-- Saat dilepas
                    _bleService.write("OFF"); 
                  },
                  onTapCancel: () { // <-- Jika jari geser keluar
                     _bleService.write("OFF");
                  },
                  child: TestButtonCard(
                    label: "RELAY",
                    icon: Icons.volume_up_outlined,
                    color: Colors.amber,
                    onTap: () {}, // onTap asli dikosongkan
                  ),
                ),
                
                // --- Tombol SEMUA LED & MATIKAN DIHAPUS ---

              ],
            ),
            const SizedBox(height: 30), // Pemisah

            // --- BAGIAN 2: TES INPUT (BEL KE APP) ---
            _buildSectionTitle(
                icon: Icons.download, title: "Tes Input (Bel ke App)"),
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                "Tekan tombol fisik di bel. Tampilan di bawah ini akan menyala jika sinyal diterima.",
                textAlign: TextAlign.center,
                style: TextStyle(color: const Color(0xFF611c24).withOpacity(0.8)),
              ),
            ),
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1 / 1.2,
              ),
              itemCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                // Kartu ini dikontrol oleh BLE
                return ParticipantCard(
                  name: "INPUT ${index + 1}", 
                  isActive: physicalButtonStatus[index],
                  activeText: "DITEKAN",
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper kecil untuk judul bagian (Warna disesuaikan)
  Widget _buildSectionTitle({required IconData icon, required String title}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF611c24), size: 20), // Warna ikon disamakan
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF611c24), // Warna teks disamakan
            ),
          ),
        ],
      ),
    );
  }
}