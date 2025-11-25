import 'dart:async';
import 'dart:convert'; // Untuk utf8.encode/decode
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

// --- UUID (HARUS SAMA DENGAN DI ESP32) ---
const String SERVICE_UUID = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
const String CHARACTERISTIC_UUID_TX = "beb5483e-36e1-4688-b7f5-ea07361b26a8"; // ESP32 -> App (Notify)
const String CHARACTERISTIC_UUID_RX = "a7a9170a-00b6-4916-86c2-3e35b716c526"; // App -> ESP32 (Write)

class BleService {
  // --- Singleton Pattern ---
  // Ini memastikan kita hanya punya 1 instance BleService di seluruh aplikasi
  BleService._privateConstructor();
  static final BleService _instance = BleService._privateConstructor();
  static BleService get instance => _instance;

  // --- Variabel Internal ---
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _rxCharacteristic; // Karakteristik untuk MENULIS
  BluetoothCharacteristic? _txCharacteristic; // Karakteristik untuk MENDENGAR

  // Stream untuk data masuk (ESP32 -> App)
  final StreamController<String> _dataStreamController = StreamController<String>.broadcast();
  // Stream untuk status koneksi
  final StreamController<BluetoothConnectionState> _connectionStateController = StreamController<BluetoothConnectionState>.broadcast();
  // Stream untuk hasil scan
  final StreamController<List<ScanResult>> _scanResultsController = StreamController<List<ScanResult>>.broadcast();

  // --- Stream Publik (Untuk didengarkan oleh UI) ---
  Stream<String> get dataStream => _dataStreamController.stream;
  Stream<BluetoothConnectionState> get connectionState => _connectionStateController.stream;
  Stream<List<ScanResult>> get scanResults => _scanResultsController.stream;

  // --- Fungsi Utama ---

  Future<void> init() async {
    // Cek izin
    if (await FlutterBluePlus.isSupported == false) {
      print("BLE tidak didukung oleh perangkat ini.");
      return;
    }
    
    // Minta izin Bluetooth
    await FlutterBluePlus.adapterState.where((s) => s == BluetoothAdapterState.on).first;
  }

  void scan() {
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    FlutterBluePlus.scanResults.listen((results) {
      _scanResultsController.add(results);
    });
  }

  void stopScan() {
    FlutterBluePlus.stopScan();
  }

Future<void> connect(BluetoothDevice device) async {
    // _connectionStateController.add(BluetoothConnectionState.connecting); // <-- HAPUS BARIS INI
    try {
      await device.connect();
      _connectedDevice = device;
      _connectionStateController.add(BluetoothConnectionState.connected);
      stopScan();

      // Listener jika tiba-tiba putus
      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _connectionStateController.add(BluetoothConnectionState.disconnected);
          _connectedDevice = null;
          _txCharacteristic = null;
          _rxCharacteristic = null;
        }
      });

      await _discoverServices();
    } catch (e) {
      _connectionStateController.add(BluetoothConnectionState.disconnected);
    }
  }

  void disconnect() {
    _connectedDevice?.disconnect();
  }

  Future<void> _discoverServices() async {
    if (_connectedDevice == null) return;
    
    List<BluetoothService> services = await _connectedDevice!.discoverServices();
    for (var service in services) {
      if (service.uuid.toString() == SERVICE_UUID) {
        for (var char in service.characteristics) {
          if (char.uuid.toString() == CHARACTERISTIC_UUID_RX) {
            _rxCharacteristic = char;
          }
          if (char.uuid.toString() == CHARACTERISTIC_UUID_TX) {
            _txCharacteristic = char;
            // Langsung subscribe/mendengar di sini
            await _txCharacteristic!.setNotifyValue(true);
            _txCharacteristic!.onValueReceived.listen((value) {
              String data = utf8.decode(value);
              _dataStreamController.add(data); // Kirim data ke UI
            });
          }
        }
      }
    }
  }

// Fungsi untuk MENGIRIM PERINTAH (App -> ESP32)
  void write(String command) async{
    // --- TAMBAHAN DI SINI ---
    print("Mengirim perintah BLE: $command"); // <-- Menampilkan perintah yang dikirim
    // --- AKHIR TAMBAHAN ---

    if (_rxCharacteristic == null) {
      print("Error: Karakteristik RX (Tulis) tidak ditemukan.");
      return;
    }
    List<int> bytes = utf8.encode(command);
    await _rxCharacteristic!.write(bytes, withoutResponse: false); // Kirim perintah
  }
}