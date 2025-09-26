// lib/Admin/report_emergency.dart
import 'package:flutter/material.dart';
import 'share_location.dart'; // ✅ Correct import

class ReportEmergency extends StatelessWidget {
  const ReportEmergency({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report Emergency',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            _buildEmergencyLevelButton(
              context,
              label: 'Safe',
              borderColor: Colors.green,
            ),
            const SizedBox(height: 24),
            _buildEmergencyLevelButton(
              context,
              label: 'Moderate',
              borderColor: Colors.amber,
            ),
            const SizedBox(height: 24),
            _buildEmergencyLevelButton(
              context,
              label: 'Danger',
              borderColor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyLevelButton(
    BuildContext context, {
    required String label,
    required Color borderColor,
  }) {
    return SizedBox(
      width: 321,
      height: 120,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ShareLocationPage(), // ✅ Correct class
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
