import 'package:flutter/material.dart';

class ParticipantCard extends StatelessWidget {
  final String name;
  final bool isActive;
  final String? activeText; // Teks kustom saat aktif

  const ParticipantCard({
    super.key,
    required this.name,
    required this.isActive,
    this.activeText, // Tambahkan di constructor
  });

  @override
  Widget build(BuildContext context) {
    // Dekorasi saat aktif (menyala)
    final activeDecoration = BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF4169E1), Color(0xFF00BFFF)], // Biru cerah
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.cyan.withOpacity(0.4),
          blurRadius: 12,
          spreadRadius: 2,
        ),
      ],
    );

    // Dekorasi saat tidak aktif (gelap)
    final inactiveDecoration = BoxDecoration(
      color: Colors.black.withOpacity(0.3),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white24, width: 1),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: isActive ? activeDecoration : inactiveDecoration,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isActive ? Icons.person_pin : Icons.person_outline,
            size: 20, // Sedikit lebih kecil untuk grid 3 kolom
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12, // Dikecilkan
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            // Tampilkan 'activeText' jika ada, jika tidak tampilkan 'MENANG'
            isActive ? (activeText ?? "MENANG") : "Standby",
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w300,
              color: isActive
                  ? Colors.white
                  : Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}