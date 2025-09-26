import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;
import 'community_screen.dart';
import 'educational_screen.dart';
import 'navbar_screen.dart';
import 'report_activities_page.dart';
import 'weather_ocean_alerts_screen.dart';

class WeatherService {
  final _client = http.Client();
  final _apiKey = 'c3546aea86ac4befa4b10150025';

  Future<List<Map<String, dynamic>>> fetchHourlyForecast({
    required double lat,
    required double lon,
  }) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&units=metric&appid=$_apiKey',
    );

    final response = await _client.get(url);
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch weather data');
    }

    final json = jsonDecode(response.body);
    final List<dynamic> list = json['list'];

    return list.take(8).map((entry) {
      return {
        'time': entry['dt_txt'],
        'icon': entry['weather'][0]['icon'],
        'temp': '${entry['main']['temp'].round()}°C',
      };
    }).toList();
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ImagePicker _picker = ImagePicker();
  final Logger _log = Logger(printer: PrettyPrinter(methodCount: 0));

  int _selectedIndex = 0;
  List<Map<String, dynamic>> _weatherData = [];
  bool _loadingWeather = true;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    _log.i('Fetching weather forecast...');
    try {
      final weatherService = WeatherService();
      final data = await weatherService.fetchHourlyForecast(
        lat: 16.0431,
        lon: 120.3333,
      );
      _log.i('Raw weather data: $data');

      setState(() {
        _weatherData = data;
        _loadingWeather = false;
      });

      _log.i('Weather data loaded. Count: ${_weatherData.length}');
    } catch (e, stack) {
      _log.e('Error loading weather data', error: e, stackTrace: stack);
      setState(() => _loadingWeather = false);
    }
  }

  void _openPreview(XFile image) {
    _log.i('Opening image preview: ${image.path}');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Scan Preview')),
          body: Center(child: Image.file(File(image.path), fit: BoxFit.contain)),
        ),
      ),
    );
  }

  Future<void> _scanWithCamera() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (!mounted || image == null) return;
    _openPreview(image);
  }

  Future<void> _scanWithGallery() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (!mounted || image == null) return;
    _openPreview(image);
  }

  void _onItemTapped(int index) {
    if (index == 0) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } else if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunityScreen()));
    } else if (index == 2) {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
        builder: (_) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.camera_alt), title: const Text("Camera"), onTap: _scanWithCamera),
            ListTile(leading: const Icon(Icons.upload_file), title: const Text("Upload"), onTap: _scanWithGallery),
          ],
        ),
      );
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  IconData _getWeatherIcon(String iconCode) {
    switch (iconCode) {
      case '01d':
      case '01n':
        return Icons.wb_sunny;
      case '02d':
      case '02n':
      case '03d':
      case '03n':
      case '04d':
      case '04n':
        return Icons.cloud;
      case '09d':
      case '09n':
      case '10d':
      case '10n':
        return Icons.umbrella;
      case '11d':
      case '11n':
        return Icons.flash_on;
      case '13d':
      case '13n':
        return Icons.ac_unit;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("DASHBOARD", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Today's Forecast", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                    child: const Text("Safe to fish", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              const Text("Data from OpenWeather", style: TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WeatherOceanAlertsScreen()),
                      );
                    },
                    child: const Text("See More"),
                  ),
                ],
              ),
              SizedBox(
                height: 100,
                child: _loadingWeather
                    ? const Center(child: CircularProgressIndicator())
                    : _weatherData.isEmpty
                        ? const Center(child: Text("No weather data available"))
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _weatherData.length,
                            itemBuilder: (context, i) {
                              final item = _weatherData[i];
                              final timeLabel = i == 0 ? 'Now' : item['time'].substring(11, 16);
                              return Container(
                                width: 78,
                                height: 90,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(timeLabel, style: const TextStyle(fontSize: 12)),
                                    Icon(_getWeatherIcon(item['icon']), size: 28),
                                    Text(item['temp'], style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 94,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ReportActivitiesPage()),
                        );
                      },
                      icon: const Icon(Icons.warning),
                      label: const Text("Report Illegal\nActivities", textAlign: TextAlign.center),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo[900],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 160,
                    height: 94,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.bar_chart),
                      label: const Text("Marine Life", textAlign: TextAlign.center),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo[900],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 344,
                height: 53,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[900],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Marine Sighting →"),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Educational Resources", style: TextStyle(fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EducationalScreen()),
                      );
                    },
                    child: const Text("See More"),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: Text("PDF Placeholder")),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: Text("PDF Placeholder")),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}