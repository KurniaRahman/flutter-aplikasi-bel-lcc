import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart'; // <-- TAMBAHAN
import 'ble_service.dart'; // <-- TAMBAHAN
import 'mode_card.dart';
import 'mode_classic_screen.dart';
import 'mode_juri_screen.dart';
import 'mode_test_screen.dart'; // Nama file ini tidak diubah sesuai permintaanmu

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE LAMA DIHAPUS ---
  // bool isConnected = true;
  // String deviceName = "ESP32_Bel";

  // --- STATE BARU ---
  final BleService _bleService = BleService.instance;

  // --- FUNGSI BARU UNTUK MENAMPILKAN HASIL SCAN ---
  void _showScanResults() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StreamBuilder<List<ScanResult>>(
          stream: _bleService.scanResults,
          initialData: const [],
          builder: (c, snapshot) {
            // Filter hanya yg punya nama "SmartBel-FPN"
            var results = snapshot.data!
                .where((r) => r.device.platformName == "SmartBel-FPN")
                .toList();

            if (results.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    "Mencari 'SmartBel-FPN'...\n(Pastikan ESP32 menyala dan dalam jangkauan)",
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                var result = results[index];
                return ListTile(
                  title: Text(result.device.platformName),
                  subtitle: Text(result.device.remoteId.toString()),
                  leading: const Icon(Icons.bluetooth),
                  onTap: () {
                    // KONEKSIKAN!
                    _bleService.connect(result.device);
                    Navigator.of(context).pop(); // Tutup bottom sheet
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Latar belakang gradasi biru tua (Navy -> Midnight Blue)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF611c24), Color.fromARGB(255, 104, 53, 59)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Status Koneksi (Sudah di-update)
              _buildConnectionStatus(),

              // 2. Judul
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  "Pilih Mode Permainan",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(color: Colors.white38),
              ),

              // 3. Daftar Mode (onTap di-update)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ModeCard(
                      emoji: '⏱️',
                      title: 'Mode Klasik',
                      description:
                          'Reset otomatis oleh peserta saat tombol dilepas.',
                      onTap: () {
                        // print("Memilih Mode Klasik"); // Diganti
                        _bleService.write("M1"); // <-- KIRIM PERINTAH
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) {
                            return const ClassicModeScreen();
                          },
                        ));
                      },
                    ),
                    ModeCard(
                      emoji: '🧑‍⚖️',
                      title: 'Mode Juri / Host',
                      description: 'Reset manual oleh juri dari aplikasi ini.',
                      onTap: () {
                        // print("Memilih Mode Juri"); // Diganti
                        _bleService.write("M2"); // <-- KIRIM PERINTAH
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) {
                            return const JuryModeScreen();
                          },
                        ));
                      },
                    ),
                    ModeCard(
                      emoji: '✅',
                      title: 'Testing Bel',
                      description: 'Cek semua tombol, LED, dan buzzer.',
                      onTap: () {
                        // print("Memilih Mode Tes"); // Diganti
                        _bleService.write("M3"); // <-- KIRIM PERINTAH
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) {
                            // Nama class 'TestingModeScreen' dari file 'mode_test_screen.dart'
                            return const TestingModeScreen();
                          },
                        ));
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget helper untuk status koneksi (DI-UPDATE TOTAL)
  Widget _buildConnectionStatus() {
    return StreamBuilder<BluetoothConnectionState>(
      stream: _bleService.connectionState,
      initialData: BluetoothConnectionState.disconnected,
      builder: (context, snapshot) {
        bool isConnected = snapshot.data == BluetoothConnectionState.connected;
        String statusText = "Tidak Terhubung";

        if (isConnected) {
          statusText = "Terhubung ke SmartBel-FPN";
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Row(
            children: [
              Icon(
                isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                color: isConnected ? Colors.lightBlueAccent : Colors.grey,
              ),
              const SizedBox(width: 10),
              Text(
                statusText, // <-- Teks status dinamis
                style: TextStyle(
                  color: isConnected ? Colors.white : Colors.grey,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(isConnected ? Icons.link_off : Icons.search,
                    color: Colors.white),
                onPressed: () {
                  // --- LOGIKA SCAN/DISCONNECT ---
                  if (isConnected) {
                    _bleService.disconnect();
                  } else {
                    _bleService.scan();
                    _showScanResults();
                  }
                },
              )
            ],
          ),
        );
      },
    );
  }
}