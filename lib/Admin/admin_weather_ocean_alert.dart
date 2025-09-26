import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminWeatherOceanAlerts extends StatelessWidget {
  const AdminWeatherOceanAlerts({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    // Placeholder dynamic data (Step 1)
    final String temperature = '28°C';
    final String weatherStatus = 'Sunny';
    final String currentDate = DateFormat('MMMM dd, yyyy').format(DateTime.now());
    final String wind = '12 km/h';
    final String humidity = '68%';
    final String feelsLike = '30°C';
    final String visibility = '10 km';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weather & Ocean Alerts (Admin)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            const Icon(Icons.wb_sunny, size: 48, color: Colors.amber),
            const SizedBox(height: 8),
            Text(temperature, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(weatherStatus, style: const TextStyle(fontSize: 16)),
            Text(currentDate, style: const TextStyle(fontSize: 16, color: Colors.blueAccent)),
            const SizedBox(height: 20),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                _infoCard(Icons.air, 'Wind', wind, isSmallScreen),
                _infoCard(Icons.water_drop, 'Humidity', humidity, isSmallScreen),
                _infoCard(Icons.thermostat, 'Feels like', feelsLike, isSmallScreen),
                _infoCard(Icons.visibility, 'Visibility', visibility, isSmallScreen),
              ],
            ),

            const SizedBox(height: 24),
            const Divider(thickness: 1),
            const SizedBox(height: 8),
            const Text('Fishing Safety Indicator', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            _safetyRow('Yesterday', 'Moderate', Colors.amber),
            const SizedBox(height: 6),
            _safetyRow('Today', 'Safe to fish', Colors.green),
            const SizedBox(height: 6),
            _safetyRow('Tomorrow', 'Safe to fish', Colors.green),

            const SizedBox(height: 24),
            const Text('Tide Levels', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _smoothTideGraph(),

            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                _tideBox('High Tide', 'Today', '3:45 PM'),
                _tideBox('Low Tide', 'Tomorrow', '9:25 AM'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _infoCard(IconData icon, String label, String value, bool small) {
    return SizedBox(
      width: small ? 150 : 160,
      height: 70,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _safetyRow(String label, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  static Widget _tideBox(String title, String subtitle, String time) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 12)),
          Text(time, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  static Widget _smoothTideGraph() {
    final tideHeights = [2.5, 1.0, 1.8, 0.8, 2.3];
    final timeLabels = ['3AM', '6AM', '9AM', '12PM', '3PM'];

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(tideHeights.length, (i) {
          final heightFactor = tideHeights[i] / 3.0;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  height: 70 * heightFactor,
                  decoration: BoxDecoration(
                    color: Colors.lightBlueAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(timeLabels[i], style: const TextStyle(fontSize: 10)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
